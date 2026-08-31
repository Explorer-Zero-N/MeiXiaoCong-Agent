# -*- coding: utf-8 -*-
#
import os

from dotenv import load_dotenv

from .conf import ConfigManager

__all__ = ['BASE_DIR', 'PROJECT_DIR', 'VERSION', 'CONFIG']

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PROJECT_DIR = os.path.dirname(BASE_DIR)
LOG_DIR = os.getenv('MAXKB_LOG_DIR', os.path.join(PROJECT_DIR, 'logs'))
VERSION = '2.0.0'

# load environment variables from .env file
load_dotenv()
CONFIG = ConfigManager.load_user_config(root_path=os.getenv('MAXKB_CONF_DIR', PROJECT_DIR))

