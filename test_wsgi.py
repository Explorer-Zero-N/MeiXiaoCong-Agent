import os
import sys
import traceback
from wsgiref.simple_server import make_server

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'maxkb.settings')
os.environ.setdefault('MAXKB_CONFIG_TYPE', 'ENV')
os.environ.setdefault('MAXKB_DB_NAME', 'maxkb')
os.environ.setdefault('MAXKB_DB_HOST', '127.0.0.1')
os.environ.setdefault('MAXKB_DB_PORT', '5432')
os.environ.setdefault('MAXKB_DB_USER', 'root')
os.environ.setdefault('MAXKB_DB_PASSWORD', 'Password123@postgres')
os.environ.setdefault('MAXKB_REDIS_HOST', '127.0.0.1')
os.environ.setdefault('MAXKB_REDIS_PORT', '6379')
os.environ.setdefault('MAXKB_REDIS_PASSWORD', '')
os.environ.setdefault('MAXKB_DEBUG', 'True')
os.environ.setdefault('PYTHONPATH', './apps')

import sys
sys.path.insert(0, './apps')

import django
django.setup()

from django.core.handlers.wsgi import WSGIHandler

application = WSGIHandler()

def test_app(environ, start_response):
    try:
        def my_start_response(status, headers, exc_info=None):
            return start_response(status, headers, exc_info)
        
        response = application(environ, my_start_response)
        
        # 强制迭代来触发可能的序列化异常
        def iterate_response():
            try:
                for chunk in response:
                    yield chunk
            except Exception:
                traceback.print_exc()
                raise
        return iterate_response()
    except Exception as e:
        traceback.print_exc()
        raise

if __name__ == '__main__':
    httpd = make_server('', 8081, test_app)
    print("Serving on port 8081...")
    httpd.handle_request()
