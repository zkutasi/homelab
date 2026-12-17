import hashlib


def urbackup_login_hash(password, salt, rnd, pbkdf2_rounds=0):
    # The password hash the UrBackup web API's login expects, as its web UI computes it: md5(salt + password),
    # strengthened with PBKDF2-HMAC-SHA256 when the server asks for rounds, then md5 with the login's random value
    password_md5 = hashlib.md5((salt + password).encode()).digest()
    hashed = password_md5.hex()
    if int(pbkdf2_rounds) > 0:
        hashed = hashlib.pbkdf2_hmac('sha256', password_md5, salt.encode(), int(pbkdf2_rounds)).hex()
    return hashlib.md5((rnd + hashed).encode()).hexdigest()


def urbackup_settings_form(settings):
    # A client's settings, as read from the web API, in the form its save takes back: a setting with a scope comes as
    # {"value": ..., "use": ...} and is saved as <name> and <name>.use; lists are read-only
    form = {}
    for name, setting in settings.items():
        if isinstance(setting, dict):
            if 'value' in setting:
                form[name] = setting['value']
            if 'use' in setting:
                form[name + '.use'] = setting['use']
        elif not isinstance(setting, list):
            form[name] = setting
    return form


class FilterModule(object):
    def filters(self):
        return {
            'urbackup_login_hash': urbackup_login_hash,
            'urbackup_settings_form': urbackup_settings_form,
        }
