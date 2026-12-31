"""Check the archived CV1 application images offline. Never contacts a pendant."""
import hashlib
import json
import struct
import zipfile
from pathlib import Path


def verify(path, version):
    with zipfile.ZipFile(path) as archive:
        if sorted(archive.namelist()) != ['manifest.json', 'omi.signed.bin']:
            raise ValueError('Expected only the CV1 application and manifest')
        manifest = json.loads(archive.read('manifest.json'))
        item, = manifest['files']
        data = archive.read('omi.signed.bin')
    expected = dict(file='omi.signed.bin', board='omi', soc='nrf5340', type='application',
                    image_index='0', version_MCUBOOT='3.0.26', size=len(data))
    if any(item.get(k) != value for k, value in expected.items()):
        raise ValueError(f'Unexpected CV1 manifest: {path}')
    if data[:4] != bytes.fromhex('3d b8 f3 96') or struct.unpack_from('<BBH', data, 20) != (3, 0, 26):
        raise ValueError(f'Unexpected MCUboot header: {path}')
    if version.encode('ascii') + b'\0' not in data:
        raise ValueError(f'Missing firmware revision {version}')
    print(f'{version}: {len(data)} bytes, application only')


if __name__ == '__main__':
    images = Path(__file__).parent / 'images'
    hashes = {name: digest for digest, name in
              (line.split() for line in (images / 'SHA256SUMS').read_text().splitlines())}
    for version in ['3.0.26'] + [f'3.0.26+gest{i}' for i in (*range(1, 10), 11)]:
        path = images / f'Omi_CV1_OTA_v{version}.zip'
        if hashlib.sha256(path.read_bytes()).hexdigest() != hashes[path.name]:
            raise ValueError(f'Checksum mismatch: {path}')
        verify(path, version)
