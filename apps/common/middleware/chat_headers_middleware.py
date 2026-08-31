# coding=utf-8
"""
    @project: maxkb
    @Author：虎
    @file： static_headers_middleware.py
    @date：2024/3/13 18:26
    @desc:
"""
from django.utils.deprecation import MiddlewareMixin

from common.cache_data.application_access_token_cache import get_application_access_token
from maxkb.const import CONFIG
from html import escape


class ChatHeadersMiddleware(MiddlewareMixin):
    def process_response(self, request, response):

        if request.path.startswith(CONFIG.get_chat_path()) and not request.path.startswith(
                CONFIG.get_chat_path() + '/api'):
            access_token = request.path.replace(CONFIG.get_chat_path() + '/', '')
            if access_token.__contains__('/') or access_token == 'undefined':
                return response
            application_access_token = get_application_access_token(access_token, True)
            if application_access_token is not None:
                white_active = application_access_token.get('white_active', False)
                white_list = application_access_token.get('white_list', [])
                application_icon = escape(application_access_token.get('application_icon') or '')
                application_name = escape(application_access_token.get('application_name') or '')
                if white_active:
                    # 添加自定义的响应头
                    response[
                        'Content-Security-Policy'] = f'frame-ancestors {" ".join(white_list)}'
                import re
                content_str = response.content.decode('utf-8')
                # 动态替换 favicon，兼容可能带有 query 参数如 v=2.0 的情况
                content_str = re.sub(r'<link rel="icon" href="\./favicon\.ico(\?v=[\d\.]+)?\"\s*/>', f'<link rel="icon" href="{application_icon}" />', content_str)
                # 动态替换标题，匹配任意 title 内容
                content_str = re.sub(r'<title>.*?</title>', f'<title>{application_name}</title>', content_str)
                response.content = content_str.encode("utf-8")
        return response
