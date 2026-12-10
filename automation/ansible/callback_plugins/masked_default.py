from __future__ import annotations

DOCUMENTATION = """
    name: masked_default
    type: stdout
    short_description: The default callback, with secret inventory values and returned secrets masked
    description:
      - Collects the values of inventory variables whose names look like secrets, and their base64 form.
      - Also collects secret-named keys nested in other inventory variables, after templating them.
      - Learns secrets that tasks return under secret-named keys (API tokens, JWTs, session ids, cookies).
      - Replaces them with C(********) in task results and diffs before anything is displayed.
      - Under ansible-runner (ansible-navigator), masks its event data too.
    extends_documentation_fragment:
      - default_callback
      - result_format_callback
"""

import base64
import re

from ansible.plugins.callback.default import CallbackModule as DefaultCallbackModule

SECRET_NAME = re.compile(r"(password|passwd|_pass$|token|secret|api_?key|authkey|_key$|passphrase|authentication|(^|_)pat(_|$))", re.IGNORECASE)
RUNTIME_NAME = re.compile(SECRET_NAME.pattern + r"|jwt|(^|[_-])sid$|cookie|session|authorization", re.IGNORECASE)
MIN_LENGTH = 6
RUNTIME_MIN_LENGTH = 16
MASK = "********"


def _strings(value):
    if isinstance(value, str):
        yield value
    elif isinstance(value, dict):
        for item in value.values():
            yield from _strings(item)
    elif isinstance(value, (list, tuple)):
        for item in value:
            yield from _strings(item)


def _nested_secrets(value, pattern=SECRET_NAME):
    """Strings under keys matching the pattern, at any depth of a value."""
    if isinstance(value, dict):
        for key, item in value.items():
            if isinstance(key, str) and pattern.search(key):
                yield from _strings(item)
            else:
                yield from _nested_secrets(item, pattern)
    elif isinstance(value, (list, tuple)):
        for item in value:
            yield from _nested_secrets(item, pattern)


class CallbackModule(DefaultCallbackModule):
    CALLBACK_VERSION = 2.0
    CALLBACK_TYPE = "stdout"
    CALLBACK_NAME = "masked_default"

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self._secrets = set()
        self._pattern = None
        capture = getattr(type(self), "capture_event_data", None)
        if capture is not None and not getattr(capture, "masked", False):
            self._wrap_capture(capture)

    def _wrap_capture(self, capture):
        def masked_capture(_self, event, **event_data):
            if isinstance(event_data.get("res"), dict):
                _self._learn(event_data["res"])
            return capture(_self, event, **_self._mask(event_data))

        masked_capture.masked = True
        type(self).capture_event_data = masked_capture

    def _collect(self, play):
        try:
            hostvars = play.get_variable_manager().get_vars(play=play).get("hostvars", {})
            hosts = list(hostvars.keys())
        except Exception:
            return
        for host in hosts:
            try:
                host_vars = hostvars[host]
                raw_vars = hostvars.raw_get(host)
                names = [name for name in raw_vars.keys() if SECRET_NAME.search(name)]
            except Exception:
                continue
            texts = []
            for name in names:
                try:
                    texts.extend(_strings(host_vars[name]))
                except Exception:
                    continue
            for name, value in raw_vars.items():
                if name not in names:
                    try:
                        texts.extend(_nested_secrets(host_vars[name]))
                    except Exception:
                        texts.extend(text for text in _nested_secrets(value) if "{{" not in text)
            for text in texts:
                if len(text) >= MIN_LENGTH:
                    self._secrets.add(text)
                    self._secrets.add(base64.b64encode(text.encode()).decode())
        self._compile()

    def _compile(self):
        if self._secrets:
            ordered = sorted(self._secrets, key=len, reverse=True)
            self._pattern = re.compile("|".join(re.escape(secret) for secret in ordered))

    def _learn(self, value):
        """Registers what a task returned under secret-named keys, so later output masks it too"""
        new = {text for text in _nested_secrets(value, RUNTIME_NAME) if len(text) >= RUNTIME_MIN_LENGTH}
        if not new <= self._secrets:
            self._secrets |= new
            self._compile()

    def _mask(self, value):
        if self._pattern is None:
            return value
        if isinstance(value, str):
            return self._pattern.sub(MASK, value)
        if isinstance(value, dict):
            for key in list(value.keys()):
                value[key] = self._mask(value[key])
            return value
        if isinstance(value, list):
            for index, item in enumerate(value):
                value[index] = self._mask(item)
            return value
        if isinstance(value, tuple):
            return tuple(self._mask(item) for item in value)
        return value

    def v2_playbook_on_play_start(self, play):
        self._collect(play)
        super().v2_playbook_on_play_start(play)

    def _masked(self, result):
        self._learn(result._result)
        self._mask(result._result)
        return result

    def v2_runner_on_ok(self, result):
        super().v2_runner_on_ok(self._masked(result))

    def v2_runner_on_failed(self, result, ignore_errors=False):
        super().v2_runner_on_failed(self._masked(result), ignore_errors=ignore_errors)

    def v2_runner_on_skipped(self, result):
        super().v2_runner_on_skipped(self._masked(result))

    def v2_runner_on_unreachable(self, result):
        super().v2_runner_on_unreachable(self._masked(result))

    def v2_runner_item_on_ok(self, result):
        super().v2_runner_item_on_ok(self._masked(result))

    def v2_runner_item_on_failed(self, result):
        super().v2_runner_item_on_failed(self._masked(result))

    def v2_runner_item_on_skipped(self, result):
        super().v2_runner_item_on_skipped(self._masked(result))

    def v2_runner_retry(self, result):
        super().v2_runner_retry(self._masked(result))

    def v2_runner_on_async_failed(self, result):
        super().v2_runner_on_async_failed(self._masked(result))

    def v2_on_file_diff(self, result):
        super().v2_on_file_diff(self._masked(result))
