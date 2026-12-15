# DAIDE CODE

```
██████╗  █████╗ ██╗██████╗ ███████╗
██╔══██╗██╔══██╗██║██╔══██╗██╔════╝
██║  ██║███████║██║██║  ██║█████╗
██║  ██║██╔══██║██║██║  ██║██╔══╝
██████╔╝██║  ██║██║██████╔╝███████╗
╚═════╝ ╚═╝  ╚═╝╚═╝╚═════╝ ╚══════╝
   ██████╗ ██████╗ ██████╗ ███████╗
  ██╔════╝██╔═══██╗██╔══██╗██╔════╝
  ██║     ██║   ██║██║  ██║█████╗
  ██║     ██║   ██║██║  ██║██╔══╝
  ╚██████╗╚██████╔╝██████╔╝███████╗
   ╚═════╝ ╚═════╝ ╚═════╝ ╚══════╝
```

Lệnh `daide` chạy **Claude Code** (giữ nguyên system prompt, công cụ, agent, lệnh `/`) nhưng dùng model **SubQ Savant** của [SubQ](https://docs.subq.ai/) thay cho Claude. Đây là dự án cá nhân, không phải sản phẩm chính thức của Anthropic hay SubQ.

Mọi thứ nằm trong một thư mục riêng: cấu hình, lịch sử chat, CLAUDE.md và memory của `daide` tách hẳn khỏi `~/.claude`. Lệnh `claude` thường không bị ảnh hưởng.

```
daide ──►  Claude Code (CLAUDE_CONFIG_DIR=claude-home/)
             │  Anthropic Messages API
             ▼
           LiteLLM proxy 127.0.0.1:4141   (.venv riêng, tự bật khi chạy daide)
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
4. Tạo lệnh `daide` trong `~/.local/bin` (đổi bằng `DAIDE_BIN_DIR=... ./install.sh`).

## Dùng

```bash
daide key            # dán SubQ API key (lần đầu, hoặc khi đổi key)
daide test           # gọi thẳng API SubQ để kiểm tra key
cd ~/du-an-cua-ban
daide                # mở DAIDE CODE
daide -p "câu hỏi"   # hỏi một lần rồi thoát (nhận mọi tham số của claude)
daide status         # proxy đang chạy hay tắt
daide stop           # tắt proxy chạy ngầm
daide log            # xem log proxy (khi gặp lỗi)
```

Tuỳ chọn qua biến môi trường:

| Biến | Mặc định | Ý nghĩa |
|---|---|---|
| `SUBQ_MODEL` | `subq-savant-latest` | Model SubQ, ví dụ ghim bản `subq-savant-1.4` |
| `SUBQ_PROXY_PORT` | `4141` | Cổng proxy cục bộ |

## Giao diện DAIDE CODE

- Logo DAIDE CODE hiện khi chạy `install.sh` và khi mở `daide` (không hiện với `daide -p`). Đặt `NO_COLOR=1` để tắt màu.
- Thanh trạng thái dưới khung chat: `◆ DAIDE CODE │ model │ thư mục`.
- Dòng thông báo `◆ DAIDE CODE · ...` khi mở phiên, và tiêu đề tab terminal là `DAIDE CODE`.
- Các nhãn trong phiên được gắn bằng cài đặt có sẵn của Claude Code (`statusLine`, `companyAnnouncements`, qua `--settings`). Chương trình Claude Code không bị sửa, nên màn hình chào của Claude Code vẫn hiện bên dưới logo.

## Cấu trúc

| Đường dẫn | Vai trò | Commit? |
|---|---|---|
| `bin/daide` | Lệnh khởi chạy | có |
| `bin/banner.sh`, `bin/statusline.sh` | Logo và thanh trạng thái | có |
| `install.sh` | Cài đặt | có |
| `litellm.yaml` | Cấu hình proxy | có |
| `templates/settings.json` | Settings mặc định cho claude-home | có |
| `.env` | API key + mật khẩu proxy | **không** |
| `.venv/`, `logs/` | Môi trường Python, log proxy | không |
| `claude-home/` | Cấu hình, lịch sử, memory của daide | không |

## Lưu ý

- **Chế độ quyền** (Shift+Tab để chuyển, hoặc `--permission-mode`). Đã thử với SubQ:

  | Chế độ | Kết quả |
  |---|---|
  | default | Chạy được. Hỏi trước khi sửa file hoặc chạy lệnh. |
  | acceptEdits | Chạy được. Sửa file không hỏi. |
  | plan | Chạy được. Chỉ lập kế hoạch, không sửa file. |
  | auto | Chạy một phần. Sửa file và lệnh chỉ đọc vẫn chạy; thao tác cần bộ kiểm tra an toàn (subagent, lệnh rủi ro) bị từ chối khi chạy `-p`, hoặc phải tự duyệt khi chạy tương tác, vì bộ kiểm tra nằm trên server Anthropic và chỉ dùng được với model Claude. |

- **Công cụ và MCP:** Bash (nhiều lần gọi liên tiếp), Read, Write, subagent và MCP (thêm bằng `daide mcp add ...` hoặc `--mcp-config`) đều chạy được. MCP đã cài cho `claude` thường không tự có trong `daide`, vì cấu hình tách riêng.
- Dòng `[claude-code:unrecognized_model]` khi khởi động là cảnh báo vô hại: Claude Code không biết tên model SubQ.
- Savant chỉ nhận `temperature = 1`. Proxy tự bỏ `temperature`, `top_p`, `top_k` và các tham số SubQ không hỗ trợ, đồng thời tự thử lại khi gặp 429 hoặc 5xx.
- Proxy tự khởi động lại khi bạn đổi key bằng `daide key`.
- `daide` tắt tự cập nhật và lưu lượng phụ của Claude Code (`DISABLE_AUTOUPDATER`, `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC`).
- Chi phí tính theo SubQ (token suy luận tính như output). Xem số dư ở https://console.subq.ai.

## Xử lý lỗi

| Thông báo | Cách xử lý |
|---|---|
| `Missing function_call_output for call_id` | Proxy cũ còn chạy với cấu hình cũ: `daide stop` rồi mở lại `daide` |
| `401 ... Invalid or unknown API key` | `daide key` để nhập lại key, rồi `daide test` |
| `402 insufficient_credits` | Nạp credit ở console.subq.ai |
| `429 rate_limit_exceeded` | Đợi một chút; Savant giới hạn 250 request/phút, 10 request đồng thời |
| `Proxy không lên được` | `daide log` xem lỗi; kiểm tra cổng 4141 có bị chiếm không |
| `Chưa cài. Chạy: .../install.sh` | Chạy `./install.sh` trong thư mục repo |

## Gỡ bỏ

```bash
daide stop
rm ~/.local/bin/daide
rm -rf ~/subq-cli
```
