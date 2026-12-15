# subq-cli

Chạy **Claude Code** (giữ nguyên system prompt, công cụ, agent, lệnh `/`) nhưng dùng model **SubQ Savant** của [SubQ](https://docs.subq.ai/) thay cho Claude. Đây là dự án cá nhân, không phải sản phẩm chính thức của Anthropic hay SubQ.

Mọi thứ nằm trong một thư mục riêng: cấu hình, lịch sử chat, CLAUDE.md và memory của `subq` tách hẳn khỏi `~/.claude`. Lệnh `claude` thường không bị ảnh hưởng.

```
subq  ──►  Claude Code (CLAUDE_CONFIG_DIR=claude-home/)
             │  Anthropic Messages API
             ▼
           LiteLLM proxy 127.0.0.1:4141   (.venv riêng, tự bật khi chạy subq)
             │  OpenAI-compatible API
             ▼
           https://api.subq.ai/v1  (subq-savant-latest, context 4M token)
```

## Yêu cầu

- macOS hoặc Linux
- [Claude Code](https://code.claude.com/docs/en/setup) đã cài (lệnh `claude`)
- `uv` (khuyên dùng) hoặc Python 3.10+
- `curl`, `lsof`, `openssl`
- SubQ API key, lấy ở https://console.subq.ai/api-keys

## Cài đặt

```bash
git clone https://github.com/Penz7/subq-cli.git ~/subq-cli
cd ~/subq-cli
./install.sh
```

`install.sh` sẽ:
1. Tạo `.venv` riêng và cài LiteLLM proxy.
2. Tạo `.env` (chmod 600) với mật khẩu proxy cục bộ ngẫu nhiên.
3. Tạo `claude-home/` làm thư mục cấu hình Claude riêng.
4. Tạo lệnh `subq` trong `~/.local/bin` (đổi bằng `SUBQ_BIN_DIR=... ./install.sh`).

## Dùng

```bash
subq key            # dán SubQ API key (lần đầu, hoặc khi đổi key)
subq test           # gọi thẳng API SubQ để kiểm tra key
cd ~/du-an-cua-ban
subq                # mở Claude Code chạy bằng SubQ
subq -p "câu hỏi"   # hỏi một lần rồi thoát (nhận mọi tham số của claude)
subq status         # proxy đang chạy hay tắt
subq stop           # tắt proxy chạy ngầm
subq log            # xem log proxy (khi gặp lỗi)
```

Tuỳ chọn qua biến môi trường:

| Biến | Mặc định | Ý nghĩa |
|---|---|---|
| `SUBQ_MODEL` | `subq-savant-latest` | Model SubQ, ví dụ ghim bản `subq-savant-1.4` |
| `SUBQ_PROXY_PORT` | `4141` | Cổng proxy cục bộ |

## Cấu trúc

| Đường dẫn | Vai trò | Commit? |
|---|---|---|
| `bin/subq` | Lệnh khởi chạy | có |
| `install.sh` | Cài đặt | có |
| `litellm.yaml` | Cấu hình proxy | có |
| `templates/settings.json` | Settings mặc định cho claude-home | có |
| `.env` | API key + mật khẩu proxy | **không** |
| `.venv/`, `logs/` | Môi trường Python, log proxy | không |
| `claude-home/` | Cấu hình, lịch sử, memory của subq | không |

## Lưu ý

- **Auto mode không dùng được.** Bộ kiểm tra an toàn của auto mode chạy trên server Anthropic và chỉ hoạt động với model Claude. `subq` mặc định hỏi trước mỗi thao tác. Nhấn Shift+Tab để chuyển sang accept edits nếu muốn (khi đó không có bước kiểm tra nào).
- Dòng `[claude-code:unrecognized_model]` khi khởi động là cảnh báo vô hại: Claude Code không biết tên model SubQ.
- Savant chỉ nhận `temperature = 1`. Proxy tự bỏ `temperature`, `top_p`, `top_k` và các tham số SubQ không hỗ trợ, đồng thời tự thử lại khi gặp 429 hoặc 5xx.
- Proxy tự khởi động lại khi bạn đổi key bằng `subq key`.
- `subq` tắt tự cập nhật và lưu lượng phụ của Claude Code (`DISABLE_AUTOUPDATER`, `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC`).
- Chi phí tính theo SubQ (token suy luận tính như output). Xem số dư ở https://console.subq.ai.

## Xử lý lỗi

| Thông báo | Cách xử lý |
|---|---|
| `401 ... Invalid or unknown API key` | `subq key` để nhập lại key, rồi `subq test` |
| `402 insufficient_credits` | Nạp credit ở console.subq.ai |
| `429 rate_limit_exceeded` | Đợi một chút; Savant giới hạn 250 request/phút, 10 request đồng thời |
| `Proxy không lên được` | `subq log` xem lỗi; kiểm tra cổng 4141 có bị chiếm không |
| `Chưa cài. Chạy: .../install.sh` | Chạy `./install.sh` trong thư mục repo |

## Gỡ bỏ

```bash
subq stop
rm ~/.local/bin/subq
rm -rf ~/subq-cli
```
