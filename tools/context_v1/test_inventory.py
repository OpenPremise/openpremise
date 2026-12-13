"""Declaration pairs for the optional whole-file route."""
from pathlib import Path
import sys
import unittest
sys.path.insert(0, str(Path(__file__).resolve().parent))
import reader


def inspect(pack, source):
    m = reader.load(reader.HERE.parent / 'collectors' / ('lh_' + pack.replace('-', '_') + '_v2.py'))
    return reader.collect(m, source.encode())['checks']


class InventoryTests(unittest.TestCase):
    def test_context_lifetime(self):
        source = """import ssl
import socket
def open_client():
    ctx = ssl.create_default_context(ssl.Purpose.SERVER_AUTH)
    ctx.check_hostname = True
    ctx.verify_mode = ssl.CERT_REQUIRED
    with socket.create_connection(("db.example",443)) as stream:
        return ctx.wrap_socket(stream,server_hostname="db.example")
"""
        for label in ('ctx', 'client_context'):
            data = source.replace('ctx',label)
            check = lambda s: inspect('tls-client-verify',s)
            self.assertEqual(check(data),[True]*3)
            self.assertEqual(check(data.replace('True','False')),[False,True,True])
            self.assertIsNone(check(data.replace('True','enabled')))
            self.assertIsNone(check(data.replace('with socket',label+'.verify_mode = ssl.CERT_NONE\n    with socket')))

    def test_sql_receiver(self):
        source = """from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession
async def lookup(session: AsyncSession, key):
    return await session.execute(text("SELECT 1 FROM t WHERE id = :k"), {"k": key})
"""
        check = lambda s: inspect('sqlalchemy-binds',s)
        self.assertEqual(check(source),[True])
        self.assertIsNone(check(source.replace(': key}',': session}')))
        self.assertIsNone(check(source.replace(': key}',': compute()}')))

    def test_constructor_link(self):
        source = """import sqlalchemy
import sqlalchemy.ext.asyncio
class Reader:
    def __init__(self, db: sqlalchemy.ext.asyncio.AsyncConnection):
        self.db = db
    async def lookup(self, key):
        return await self.db.execute(sqlalchemy.text("SELECT id FROM t WHERE id = :k"), {"k": key})
"""
        check = lambda s: inspect('sqlalchemy-binds',s)
        self.assertEqual(check(source),[True])
        for trigger in ('self.db = db','return await'):
            self.assertIsNone(check(source.replace(trigger,'self = other\n        '+trigger)))

    def test_cost(self):
        source = """from argon2 import PasswordHasher, Type
COST = 64 * 1024
hasher = PasswordHasher(type=Type.ID, time_cost=3, memory_cost=COST, parallelism=2, hash_len=32, salt_len=16)
def hash_value(data):
    return hasher.hash(data)
"""
        check = lambda s: inspect('argon2id-params',s)
        self.assertEqual(check(source),[True]*6)
        self.assertFalse(all(check(source.replace('64 *','32 *'))))
        self.assertIsNone(check(source.replace('64 *','coefficient *')))


if __name__ == '__main__':
    unittest.main()
