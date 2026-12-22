# The Python of the hosts that run the repository's Python scripts (synology216's DSM ships 3.8), with the tested
# scripts' modules at the hosts' versions
FROM python:3.8.20-slim
COPY requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir --disable-pip-version-check --root-user-action=ignore -q -r /tmp/requirements.txt \
 && rm /tmp/requirements.txt
