#!/usr/bin/env python3
import base64
import json
import time
import urllib.parse
import urllib.request
from pathlib import Path

from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import ec
from cryptography.hazmat.primitives.asymmetric.utils import decode_dss_signature

KEY_ID = "YQHNLVGDWK"
ISSUER_ID = "f026f849-65f1-4ca4-9d49-1b6764131f40"
TEAM_ID = "GU9WTSTX9M"
PRIVATE_KEY_PATH = Path.home() / ".appstoreconnect/private_keys/AuthKey_YQHNLVGDWK.p8"
DEVICE_UDID = "00008140-001E4DA41A8B001C"
BUNDLE_ID = "com.alfredang.sgcarpark"
PROFILE_NAME = "SG Carpark Development"


def b64url(data: bytes) -> str:
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode()


def jwt() -> str:
    key = serialization.load_pem_private_key(PRIVATE_KEY_PATH.read_bytes(), password=None)
    now = int(time.time())
    header = {"alg": "ES256", "kid": KEY_ID, "typ": "JWT"}
    payload = {"iss": ISSUER_ID, "iat": now, "exp": now + 1200, "aud": "appstoreconnect-v1"}
    signing_input = f"{b64url(json.dumps(header, separators=(',', ':')).encode())}.{b64url(json.dumps(payload, separators=(',', ':')).encode())}".encode()
    der_signature = key.sign(signing_input, ec.ECDSA(hashes.SHA256()))
    r, s = decode_dss_signature(der_signature)
    raw_signature = r.to_bytes(32, "big") + s.to_bytes(32, "big")
    return f"{signing_input.decode()}.{b64url(raw_signature)}"


TOKEN = jwt()


def request(method: str, path: str, body: dict | None = None) -> dict:
    url = "https://api.appstoreconnect.apple.com" + path
    data = None if body is None else json.dumps(body).encode()
    req = urllib.request.Request(
        url,
        data=data,
        method=method,
        headers={
            "Authorization": f"Bearer {TOKEN}",
            "Content-Type": "application/json",
        },
    )
    try:
        with urllib.request.urlopen(req) as response:
            payload = response.read()
    except urllib.error.HTTPError as error:
        detail = error.read().decode()
        raise SystemExit(f"{method} {url} failed: HTTP {error.code}\n{detail}") from error
    return json.loads(payload.decode()) if payload else {}


def find_one(path: str, filter_key: str, value: str) -> dict | None:
    query = urllib.parse.urlencode({f"filter[{filter_key}]": value})
    data = request("GET", f"{path}?{query}")
    return next(iter(data.get("data", [])), None)


bundle = find_one("/v1/bundleIds", "identifier", BUNDLE_ID)
if bundle is None:
    bundle = request(
        "POST",
        "/v1/bundleIds",
        {
            "data": {
                "type": "bundleIds",
                "attributes": {
                    "identifier": BUNDLE_ID,
                    "name": "SG Carpark",
                    "platform": "IOS",
                },
            }
        },
    )["data"]

devices = request("GET", f"/v1/devices?{urllib.parse.urlencode({'filter[udid]': DEVICE_UDID})}")["data"]
if not devices:
    raise SystemExit(f"Device {DEVICE_UDID} is not registered in Apple Developer.")
device = devices[0]

certificates = request(
    "GET",
    f"/v1/certificates?{urllib.parse.urlencode({'filter[certificateType]': 'DEVELOPMENT'})}",
)["data"]
if not certificates:
    raise SystemExit("No Apple Development certificate found in App Store Connect.")

certificate = certificates[0]

profile = request(
    "POST",
    "/v1/profiles",
    {
        "data": {
            "type": "profiles",
            "attributes": {
                "name": PROFILE_NAME,
                "profileType": "IOS_APP_DEVELOPMENT",
            },
            "relationships": {
                "bundleId": {"data": {"type": "bundleIds", "id": bundle["id"]}},
                "certificates": {"data": [{"type": "certificates", "id": certificate["id"]}]},
                "devices": {"data": [{"type": "devices", "id": device["id"]}]},
            },
        }
    },
)["data"]

content = base64.b64decode(profile["attributes"]["profileContent"])
out = Path.home() / "Library/MobileDevice/Provisioning Profiles" / f"{profile['id']}.mobileprovision"
out.write_bytes(content)
print(json.dumps({
    "profile_id": profile["id"],
    "profile_uuid": profile["attributes"]["uuid"],
    "profile_name": profile["attributes"]["name"],
    "bundle_id": BUNDLE_ID,
    "device": device["attributes"].get("name"),
    "path": str(out),
}, indent=2))
