# synology216's qBittorrent music renamer, against a fake qBittorrent session, a fake Discogs and scripted answers
# covers: basics/scripts/files/synology216/qbt_renamer.py

import importlib.util
import pathlib

import pytest

SCRIPT = pathlib.Path(__file__).resolve().parents[2] / "basics/scripts/files/synology216/qbt_renamer.py"
QBIT_URL = "http://qbittorrent.test:8080"
CONFIG = {"qbit_url": QBIT_URL, "qbit_username": "admin", "qbit_password": "test-password"}
HASH = "0123456789abcdef0123456789abcdef01234567"
RELEASE = {
    "artists": [{"name": "Some Artist (2)"}],
    "title": "Night/Day",
    "year": 1999,
    "labels": [{"name": "Some Label", "catno": "SL 001"}],
}


class FakeResponse:
    def __init__(self, json=None, text="", status=200):
        self._json = json
        self.text = text
        self.status = status

    def json(self):
        return self._json

    def raise_for_status(self):
        if self.status >= 400:
            raise RuntimeError("HTTP {}".format(self.status))


class FakeSession:
    """qBittorrent's Web API: answers by path, and records every call as (method, path, params or data)"""

    def __init__(self, files=("Old Folder/01.flac", "Old Folder/02.flac"), save_path="/volume1/downloads",
                 torrents=(), login_text="Ok."):
        self.calls = []
        self.answers = {
            "/api/v2/auth/login": FakeResponse(text=login_text),
            "/api/v2/torrents/properties": FakeResponse(json={"save_path": save_path}),
            "/api/v2/torrents/files": FakeResponse(json=[{"name": name} for name in files]),
            "/api/v2/torrents/info": FakeResponse(json=list(torrents)),
        }

    def _answer(self, method, url, values):
        assert url.startswith(QBIT_URL)
        path = url[len(QBIT_URL):]
        self.calls.append((method, path, values))
        return self.answers.get(path, FakeResponse(text="Ok."))

    def get(self, url, params=None, timeout=None):
        assert timeout
        return self._answer("GET", url, params)

    def post(self, url, data=None, headers=None, timeout=None):
        assert timeout
        self.headers = headers
        return self._answer("POST", url, data)

    def posts(self):
        return [(path, data) for method, path, data in self.calls if method == "POST"]

    def __enter__(self):
        return self

    def __exit__(self, *args):
        return False


@pytest.fixture
def renamer(monkeypatch):
    spec = importlib.util.spec_from_file_location("qbt_renamer", SCRIPT)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    # No test reaches the network: Discogs answers from DISCOGS, and records its calls in DISCOGS_CALLS
    module.DISCOGS = RELEASE
    module.DISCOGS_CALLS = []

    def fake_get(url, headers=None, timeout=None):
        module.DISCOGS_CALLS.append((url, headers))
        return FakeResponse(json=module.DISCOGS)

    monkeypatch.setattr(module.requests, "get", fake_get)
    return module


@pytest.fixture
def answers(monkeypatch):
    """answers(*lines): the replies to the script's prompts, in order; running out of them fails the test"""
    prompts = []

    def give(*lines):
        replies = iter(lines)

        def fake_input(prompt=""):
            prompts.append(prompt)
            try:
                return next(replies)
            except StopIteration:
                pytest.fail("unexpected prompt: {!r}".format(prompt))

        monkeypatch.setattr("builtins.input", fake_input)
        return prompts

    return give


# The folder name built from a Discogs release

@pytest.mark.parametrize("release, expected", [
    (RELEASE, "Some Artist - Night_Day (1999 - Some Label)"),
    ({**RELEASE, "artists": [{"name": "A"}, {"name": 'B: "the" <best>?'}]}, "A & B the best - Night_Day (1999 - Some Label)"),
    ({**RELEASE, "artists": [{"name": "Various"}]}, "VA - Night_Day (1999 - Some Label)"),
    ({**RELEASE, "artists": [{"name": "Various Artists"}]}, "VA - Night_Day (1999 - Some Label)"),
    ({**RELEASE, "labels": [{"name": "Kompakt Extra", "catno": "KE 1"}]}, "Some Artist - Night_Day (1999 - Kompakt)"),
    ({**RELEASE, "labels": [{"name": "Not On Label", "catno": "none"}]}, "Some Artist - Night_Day (1999)"),
    ({**RELEASE, "artists": [{"name": "Unknown Artist"}], "title": "Untitled"}, "Unknown Artist - SL 001 (1999 - Some Label)"),
    ({"labels": RELEASE["labels"]}, " - Unknown Title (Unknown Year - Some Label)"),
])
def test_the_proposed_name(renamer, answers, release, expected):
    answers("")
    assert renamer.build_folder_name(release) == expected


@pytest.mark.parametrize("style, expected", [
    ("s1", "Night_Day - Some Artist (1999 - Some Label)"),
    ("s2", "Night_Day (1999 - Some Label)"),
])
def test_the_series_styles(renamer, answers, style, expected):
    answers(style, "y")
    assert renamer.build_folder_name(RELEASE) == expected


def test_a_part_edited_before_accepting(renamer, answers):
    prompts = answers("n", "x", "l", "Other Label (3)", "Y ")
    assert renamer.build_folder_name(RELEASE) == "Some Artist - Night_Day (1999 - Other Label)"
    assert prompts[2] == "Which part to edit? (a)rtist, (t)itle, (y)ear, (l)abel: "
    assert prompts[3] == "Enter new value for labels (current: 'Some Label'): "


def test_an_invalid_answer_asks_again(renamer, answers):
    prompts = answers("maybe", "y")
    renamer.build_folder_name(RELEASE)
    assert len(prompts) == 2


# One torrent

def test_a_discogs_release_renames_categorizes_and_moves_the_torrent(renamer, answers):
    session = FakeSession()
    answers("", "Albums")
    renamer.handle_one_torrent(session, CONFIG, HASH, "12345")
    assert renamer.DISCOGS_CALLS == [("https://api.discogs.com/releases/12345", {"User-Agent": "MusicFolderRenamer/1.0"})]
    assert session.posts() == [
        ("/api/v2/torrents/renameFolder",
         {"hash": HASH, "oldPath": "Old Folder", "newPath": "Some Artist - Night_Day (1999 - Some Label)"}),
        ("/api/v2/torrents/setCategory", {"hashes": HASH, "category": "Albums"}),
        ("/api/v2/torrents/setLocation", {"hashes": HASH, "location": "/volume1/music/Albums"}),
    ]


def test_the_discogs_token_is_sent_when_set(renamer, answers, monkeypatch):
    monkeypatch.setenv("DISCOGS_TOKEN", "test-token")
    answers("", "1")
    renamer.handle_one_torrent(FakeSession(), CONFIG, HASH, "12345")
    assert renamer.DISCOGS_CALLS[0][1]["Authorization"] == "Discogs token=test-token"


@pytest.mark.parametrize("choices, category, folder", [
    (["3"], "Compilations", "/volume1/music/Compilations and Mixes"),
    (["Series"], "Series", "/volume1/music/Series"),
    (["0", "5", "albums", "2"], "EPs", "/volume1/music/EPs"),
])
def test_the_category_by_number_or_name(renamer, answers, choices, category, folder):
    session = FakeSession()
    prompts = answers("", *choices)
    renamer.handle_one_torrent(session, CONFIG, HASH, "12345")
    assert session.posts()[1:] == [
        ("/api/v2/torrents/setCategory", {"hashes": HASH, "category": category}),
        ("/api/v2/torrents/setLocation", {"hashes": HASH, "location": folder}),
    ]
    assert len(prompts) == 1 + len(choices)


def test_skip_takes_the_folder_name_typed_in(renamer, answers):
    session = FakeSession()
    answers("Skip", "Typed Name", "2")
    renamer.handle_one_torrent(session, CONFIG, HASH, None)
    assert renamer.DISCOGS_CALLS == []
    assert session.posts()[0] == ("/api/v2/torrents/renameFolder",
                                  {"hash": HASH, "oldPath": "Old Folder", "newPath": "Typed Name"})


def test_no_discogs_release_only_categorizes(renamer, answers):
    session = FakeSession()
    answers("")
    renamer.handle_one_torrent(session, CONFIG, HASH, None)
    assert session.posts() == [("/api/v2/torrents/setCategory", {"hashes": HASH, "category": "NotFoundOnDiscogs"})]


def test_delete_removes_the_torrent_with_its_files(renamer, answers):
    session = FakeSession()
    answers("DELETE")
    renamer.handle_one_torrent(session, CONFIG, HASH, None)
    assert session.posts() == [("/api/v2/torrents/delete", {"hashes": HASH, "deleteFiles": "true"})]


def test_the_right_name_and_place_already_change_nothing(renamer, answers):
    session = FakeSession(files=["Some Artist - Night_Day (1999 - Some Label)/01.flac"], save_path="/volume1/music/EPs")
    answers("", "EPs")
    renamer.handle_one_torrent(session, CONFIG, HASH, "12345")
    assert session.posts() == [("/api/v2/torrents/setCategory", {"hashes": HASH, "category": "EPs"})]


def test_a_dry_run_changes_nothing(renamer, answers):
    renamer.DRY_RUN = True
    session = FakeSession()
    answers("", "1")
    renamer.handle_one_torrent(session, CONFIG, HASH, "12345")
    answers("delete")
    renamer.handle_one_torrent(session, CONFIG, HASH, None)
    assert session.posts() == []


def test_several_root_folders_stop_it(renamer, answers):
    session = FakeSession(files=["CD1/01.flac", "CD2/01.flac"])
    answers()
    with pytest.raises(SystemExit) as stopped:
        renamer.handle_one_torrent(session, CONFIG, HASH, "12345")
    assert stopped.value.code == 1
    assert session.posts() == []


def test_a_failed_qbittorrent_call_stops_it(renamer, answers):
    session = FakeSession()
    session.answers["/api/v2/torrents/setCategory"] = FakeResponse(status=403)
    answers("")
    with pytest.raises(RuntimeError, match="HTTP 403"):
        renamer.handle_one_torrent(session, CONFIG, HASH, None)


# Logging in and the configuration

def test_the_login(renamer):
    session = FakeSession()
    renamer.login(session, CONFIG)
    assert session.posts() == [("/api/v2/auth/login", {"username": "admin", "password": "test-password"})]
    assert session.headers == {"Referer": QBIT_URL}


def test_a_refused_login_stops_it(renamer, caplog):
    with pytest.raises(SystemExit) as stopped:
        renamer.login(FakeSession(login_text="Fails."), CONFIG)
    assert stopped.value.code == 1
    assert "qBittorrent login failed: Fails." in caplog.text


@pytest.mark.parametrize("missing", ["qbit_url", "qbit_username", "qbit_password"])
def test_an_incomplete_configuration_stops_it_before_logging_in(renamer, missing):
    session = FakeSession()
    with pytest.raises(SystemExit) as stopped:
        renamer.login(session, {key: value for key, value in CONFIG.items() if key != missing})
    assert stopped.value.code == 1
    assert session.calls == []


def test_the_configuration_file(renamer, tmp_path):
    config = tmp_path / "qbt_renamer.yaml"
    config.write_text("qbittorrent:\n  qbit_url: http://qbittorrent.test:8080\n  qbit_username: admin\n")
    assert renamer.load_config(str(config)) == {"qbit_url": QBIT_URL, "qbit_username": "admin"}
    config.write_text("other: {}\n")
    assert renamer.load_config(str(config)) == {}


@pytest.mark.parametrize("content, message", [
    (None, "Configuration file not found"),
    ("qbittorrent: [unclosed\n", "Error parsing YAML file"),
])
def test_a_missing_or_broken_configuration_file_stops_it(renamer, tmp_path, caplog, content, message):
    config = tmp_path / "qbt_renamer.yaml"
    if content is not None:
        config.write_text(content)
    with pytest.raises(SystemExit) as stopped:
        renamer.load_config(str(config))
    assert stopped.value.code == 1
    assert message in caplog.text


# The command line

def run_main(renamer, monkeypatch, session, *args):
    monkeypatch.setattr(renamer.requests, "Session", lambda: session)
    monkeypatch.setattr("sys.argv", ["qbt_renamer.py", *args])
    renamer.main()


@pytest.fixture
def config_file(tmp_path):
    config = tmp_path / "qbt_renamer.yaml"
    config.write_text("qbittorrent:\n" + "".join("  {}: {}\n".format(key, value) for key, value in CONFIG.items()))
    return str(config)


def test_one_torrent_from_the_command_line(renamer, answers, monkeypatch, config_file):
    session = FakeSession()
    answers("", "1")
    run_main(renamer, monkeypatch, session, "--config", config_file, "--torrent_hash", HASH, "--discogs_id", "12345")
    assert [path for path, data in session.posts()] == [
        "/api/v2/auth/login", "/api/v2/torrents/renameFolder", "/api/v2/torrents/setCategory",
        "/api/v2/torrents/setLocation"]


def test_without_a_hash_it_works_through_the_uncategorized_seeding_torrents(renamer, answers, monkeypatch, config_file):
    session = FakeSession(torrents=[{"name": "First", "hash": "a" * 40}, {"name": "Second", "hash": "b" * 40}])
    answers("", "delete")
    run_main(renamer, monkeypatch, session, "--config", config_file)
    assert ("GET", "/api/v2/torrents/info", {"filter": "seeding", "category": "", "limit": 50}) in session.calls
    assert session.posts()[1:] == [
        ("/api/v2/torrents/setCategory", {"hashes": "a" * 40, "category": "NotFoundOnDiscogs"}),
        ("/api/v2/torrents/delete", {"hashes": "b" * 40, "deleteFiles": "true"}),
    ]


def test_dry_run_from_the_command_line_only_logs_in(renamer, answers, monkeypatch, config_file):
    session = FakeSession()
    answers("", "1")
    run_main(renamer, monkeypatch, session, "--config", config_file, "--dry-run", "--torrent_hash", HASH,
             "--discogs_id", "12345")
    assert [path for path, data in session.posts()] == ["/api/v2/auth/login"]


def test_the_default_configuration_file(renamer, monkeypatch, tmp_path):
    monkeypatch.setenv("HOME", str(tmp_path))
    monkeypatch.setattr("sys.argv", ["qbt_renamer.py"])
    assert renamer.parse_args().config == str(tmp_path / ".config/qbt_renamer.yaml")
