"""按群开关（可选）。

默认**不启用**：``lyric_relay_per_group_switch=false`` 时所有群都用，
装上就能接龙。想一个 bot 服务多个群、只给部分群开歌词接龙时，把它设成 true：

- 没设置过的群按 ``lyric_relay_default_enabled``（默认开）走；
- 群主/管理员在群里发 ``/歌词开关 on`` / ``/歌词开关 off`` 单独切换。

状态存在 NoneBot 插件数据目录的 ``groups.json`` 里，重启不丢。
"""

import json
from pathlib import Path
from typing import Optional

from nonebot.log import logger

from .config import plugin_config

_NAME = "歌词接龙"
_state: dict[int, bool] = {}
_loaded = False


def _data_file() -> Path:
    from nonebot_plugin_localstore import get_plugin_data_dir

    return get_plugin_data_dir() / "groups.json"


def _load() -> dict[int, bool]:
    global _state, _loaded
    if _loaded:
        return _state
    _loaded = True
    try:
        raw = json.loads(_data_file().read_text(encoding="utf-8"))
        _state = {int(k): bool(v) for k, v in raw.items()}
    except FileNotFoundError:
        _state = {}
    except (OSError, ValueError, TypeError) as e:  # noqa: BLE001 —— 坏文件不影响功能
        logger.warning(f"[lyric_relay] 读取按群开关失败，按默认值走：{e}")
        _state = {}
    return _state


def _save() -> None:
    path = _data_file()
    try:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(
            json.dumps({str(k): v for k, v in sorted(_state.items())}, ensure_ascii=False, indent=2),
            encoding="utf-8",
        )
    except OSError as e:  # noqa: BLE001
        logger.warning(f"[lyric_relay] 保存按群开关失败：{e}")


def ensure_registered() -> None:
    """兼容旧接口：独立版不需要注册到别的插件，空实现。"""


def is_enabled(group_id: int, default: Optional[bool] = None) -> bool:
    """这个群要不要响应接龙。"""
    if not plugin_config.lyric_relay_per_group_switch:
        return True
    base = plugin_config.lyric_relay_default_enabled if default is None else bool(default)
    return _load().get(int(group_id), base)


def set_enabled(group_id: int, enabled: bool) -> bool:
    """设置某个群的开关，返回是否真的写入了（没启用按群模式时返回 False）。"""
    if not plugin_config.lyric_relay_per_group_switch:
        return False
    _load()[int(group_id)] = bool(enabled)
    _save()
    logger.info(f"[lyric_relay] 群 {group_id} {_NAME} → {'开' if enabled else '关'}")
    return True
