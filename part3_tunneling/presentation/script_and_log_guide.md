<div dir="rtl">

# راهنمای خط‌به‌خط اسکریپت، توابع کمکی و لاگ بخش سوم (`part3_tunneling`)

این فایل به‌عنوان مرجع سریع برای **ارائهٔ بخش سوم پروژه** تهیه شده است و سه فایل اصلی را به‌صورت کامل و خط‌به‌خط توضیح می‌دهد:

1. **اسکریپت اصلی ارائه:** [`lab/scripts/capture_part3_tunneling.sh`](../lab/scripts/capture_part3_tunneling.sh) (خط‌های `1` تا `74`)
2. **فایل توابع کمکی:** [`lab/scripts/part3_helpers.sh`](../lab/scripts/part3_helpers.sh) (خط‌های `1` تا `78`)
3. **فایل لاگ مالتی‌پلکسینگ:** [`part3_tunneling/captures/04_mux_verbose.log`](captures/04_mux_verbose.log) (خط‌های `1` تا `142` — ۱۲ بخش خودکار)

> **نکته:** با هر بار اجرای مجدد `capture_part3_tunneling.sh`، تابع `format_mux_log` هر ۱۲ سرتیتر `=== [1] ... ===` تا `=== [12] ... ===` را به‌صورت خودکار داخل `04_mux_verbose.log` درج می‌کند.

---

## فهرست مطالب

- [بخش اول: توضیح خط‌به‌خط `capture_part3_tunneling.sh`](#بخش-اول-توضیح-خطبهخط-capture_part3_tunnelingsh)
- [بخش دوم: توضیح خط‌به‌خط `part3_helpers.sh`](#بخش-دوم-توضیح-خطبهخط-part3_helperssh)
- [بخش سوم: توضیح قسمت‌به‌قسمت و خط‌به‌خط `04_mux_verbose.log`](#بخش-سوم-توضیح-قسمتبهقسمت-و-خطبهخط-04_mux_verboselog)

---

# بخش اول: توضیح خط‌به‌خط `capture_part3_tunneling.sh`

## شروع و بارگذاری توابع کمکی (خط‌های 1 تا 10)

</div>

```bash
# خط 1
#!/bin/bash
```

<div dir="rtl">

مشخص می‌کند اسکریپت باید با مفسر `bash` اجرا شود.

</div>

```bash
# خط 5
set -euo pipefail
```

<div dir="rtl">

سه قانون ایمنی در `bash` را فعال می‌کند: با `-e` در صورت خطای هر دستور اسکریپت متوقف می‌شود؛ با `-u` استفاده از متغیر تعریف‌نشده خطا می‌دهد؛ و با `-o pipefail` خطای هیچ مرحله‌ای در pipeline نادیده گرفته نمی‌شود.

</div>

```bash
# خط‌های 8 تا 10
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/part3_helpers.sh"
init_part3_env
```

<div dir="rtl">

مسیر دایرکتوری خود اسکریپت را پیدا می‌کند، فایل توابع کمکی `part3_helpers.sh` را بارگذاری (`source`) می‌کند و با `init_part3_env` مسیر فایل‌ها، دایرکتوری موقت سوکت و `trap`های پاک‌سازی را تنظیم می‌کند.

---

## [1] ریست آزمایشگاه و ثبت کلید میزبان (خط‌های 12 تا 14)

</div>

```bash
# خط 13
/scripts/reset_lab.sh
```

<div dir="rtl">

وضعیت آزمایشگاه (مثل `known_hosts` و فایل‌های قبلی) را به حالت تمیز اولیه برمی‌گرداند.

</div>

```bash
# خط 14
sshpass -p labpass ssh -o StrictHostKeyChecking=accept-new labuser@gpu-server true
```

<div dir="rtl">

یک اتصال اولیه با رمز `labpass` می‌زند و دستور بی‌اثر `true` را اجرا می‌کند تا کلید میزبان `gpu-server` در `/root/.ssh/known_hosts` ثبت شود (TOFU) و در لاگ اصلی مالتی‌پلکسینگ پیام اولین اتصال نیفتد.

---

## [2] تست ۱: دسترسی مستقیم به پورت 8888 (خط‌های 16 تا 25)

</div>

```bash
# خط 17
printf '\nTest 1 - Direct port 8888 access\n'
```

<div dir="rtl">

عنوان تست ۱ را در ترمینال چاپ می‌کند.

</div>

```bash
# خط 18
direct_status=0
```

<div dir="rtl">

متغیر ذخیرهٔ کد خروج `curl` را مقداردهی اولیه می‌کند.

</div>

```bash
# خط 19
direct_result=$(curl -sS --max-time 3 -v http://gpu-server:8888 2>&1) || direct_status=$?
```

<div dir="rtl">

تلاش می‌کند مستقیم از روی شبکه (`eth0`) به `gpu-server:8888` وصل شود. اگر شکست بخورد (انتظار: `Connection refused`)، کد خروج در `direct_status` ذخیره می‌شود تا اسکریپت متوقف نشود.

</div>

```bash
# خط 20
printf '%s\n' "$direct_result"
```

<div dir="rtl">

خروجی کامل `curl` را نمایش می‌دهد.

</div>

```bash
# خط‌های 21 تا 24
if (( direct_status != 7 )) || [[ "$direct_result" != *'Connection refused'* ]]; then
    printf 'Expected a direct TCP connection refusal on port 8888.\n' >&2
    exit 1
fi
```

<div dir="rtl">

بررسی می‌کند که حتماً خطای اتصال TCP (کد `7`) و پیام `Connection refused` رخ داده باشد؛ در غیر این صورت اسکریپت با خطا متوقف می‌شود.

</div>

```bash
# خط 25
printf 'Direct access refused (curl exit %d).\n' "$direct_status"
```

<div dir="rtl">

موفقیت تست ۱ (عدم دسترسی مستقیم به وب‌سرور داخلی) را تأیید می‌کند.

---

## [3] تست ۲: شروع کپچر و SSH Local Port Forwarding (خط‌های 27 تا 42)

</div>

```bash
# خط 28
printf '\nTest 2 - SSH local port forwarding\n'
```

<div dir="rtl">

عنوان تست ۲ را چاپ می‌کند.

</div>

```bash
# خط 29
tcpdump -i eth0 -U -w "$capture_file" 'tcp port 22 or tcp port 8888' &
```

<div dir="rtl">

`tcpdump` را روی اینترفیس شبکهٔ خارجی (`eth0`) در پس‌زمینه اجرا می‌کند تا تمام بسته‌های پورت `22` و هرگونه نشت احتمالی روی پورت `8888` را ذخیره کند.

</div>

```bash
# خط‌های 30 تا 32
tcpdump_pid=$!
sleep 1
kill -0 "$tcpdump_pid"
```

<div dir="rtl">

PID پردازش `tcpdump` را نگه می‌دارد، یک ثانیه صبر می‌کند و بررسی می‌کند که `tcpdump` زنده و فعال است.

</div>

```bash
# خط 34
: > "$mux_log"
```

<div dir="rtl">

فایل لاگ مالتی‌پلکسینگ را خالی/ایجاد می‌کند تا فقط مربوط به همین اجرا باشد.

</div>

```bash
# خط‌های 36 و 37
sshpass -p labpass ssh -f -N -L 8888:127.0.0.1:8888 -o StrictHostKeyChecking=accept-new \
    -o ExitOnForwardFailure=yes -M -S "$control_socket" -v -E "$mux_log" labuser@gpu-server
```

<div dir="rtl">

قلب بخش ۳؛ اتصال **Master** را ایجاد می‌کند:
- `-f`: پس از احراز هویت به پس‌زمینه می‌رود.
- `-N`: هیچ شل/دستوری اجرا نمی‌کند (فقط تونل باز می‌ماند).
- `-L 8888:127.0.0.1:8888`: پورت محلی `8888` کلاینت را به `127.0.0.1:8888` **در سمت سرور** فوروارد می‌کند.
- `-o ExitOnForwardFailure=yes`: اگر فوروارد پورت شکست بخورد فوری خارج می‌شود.
- `-M` و `-S "$control_socket"`: حالت Master را با سوکت کنترلی اختصاصی فعال می‌کند.
- `-v -E "$mux_log"`: لاگ دیباگ را در `$mux_log` ذخیره می‌کند.

</div>

```bash
# خط 38
sleep 1
```

<div dir="rtl">

یک ثانیه صبر می‌کند تا لیسنر پورت `8888` و سوکت کنترلی آماده شوند.

</div>

```bash
# خط 41
curl -sS --max-time 5 http://127.0.0.1:8888 -o "$response_file"
```

<div dir="rtl">

درخواست HTTP را به لوپ‌بک کلاینت می‌فرستد تا از درون تونل SSH (کانال `direct-tcpip`) به داشبورد داخلی سرور برسد و پاسخ را در `$response_file` ذخیره کند.

</div>

```bash
# خط 42
grep -F 'Internal Lab Dashboard (127.0.0.1:8888)' "$response_file"
```

<div dir="rtl">

تأیید می‌کند پاسخ HTML دریافت‌شده واقعاً صفحهٔ داشبورد داخلی سرور است.

---

## [4] تست ۳: اثبات Channel Multiplexing روی یک اتصال TCP 22 (خط‌های 44 تا 67)

</div>

```bash
# خط 45
printf '\nTest 3 - Channel multiplexing over one TCP 22 connection\n'
```

<div dir="rtl">

عنوان تست ۳ را چاپ می‌کند.

</div>

```bash
# خط‌های 46 تا 51
{
    printf '\n=== [10] Control socket metadata ===\n'
    ls -la "$tunnel_dir"
    ssh -S "$control_socket" -O check labuser@gpu-server
    printf '\n=== [11] Second channel (session) verbose log ===\n'
} >> "$mux_log" 2>&1
```

<div dir="rtl">

سرتیتر `[10]`، مجوزهای امن دایرکتوری و سوکت (`700`/`600`)، نتیجهٔ `ssh -O check` و سرتیتر `[11]` را در انتهای لاگ ثبت می‌کند.

</div>

```bash
# خط‌های 53 و 54
tcp22_conns_before=$(ss -Htn state established dst 172.28.0.10 dport = :22 | awk 'END {print NR+0}')
printf 'Active TCP 22 connections before second channel: %d\n' "$tcp22_conns_before"
```

<div dir="rtl">

تعداد اتصالات `TCP 22` برقرار (`established`) به سرور را قبل از باز کردن کانال دوم می‌شمارد و چاپ می‌کند (انتظار: `1`).

</div>

```bash
# خط‌های 57 و 58
mux_output=$(ssh -v -S "$control_socket" labuser@gpu-server 'whoami && hostname' 2>> "$mux_log")
printf 'Second channel (session) output:\n%s\n' "$mux_output"
```

<div dir="rtl">

با استفاده از **همان** سوکت کنترلی، کانال منطقی دوم (`session`) را برای اجرای `whoami && hostname` باز می‌کند؛ لاگ دیباگ در `$mux_log` و خروجی دستور در ترمینال چاپ می‌شود.

</div>

```bash
# خط‌های 60 تا 62
tcp22_conns_after=$(ss -Htn state established dst 172.28.0.10 dport = :22 | awk 'END {print NR+0}')
printf 'Active TCP 22 connections during/after second channel: %d\n' "$tcp22_conns_after"
printf 'Verbose multiplexing log saved to %s\n' "$mux_log"
```

<div dir="rtl">

دوباره تعداد اتصالات `TCP 22` برقرار را می‌شمارد و نمایش می‌دهد (انتظار: همچنان `1`).

</div>

```bash
# خط‌های 64 تا 67
if (( tcp22_conns_before != 1 || tcp22_conns_after != 1 )); then
    printf 'Expected exactly 1 established TCP 22 connection for multiplexing.\n' >&2
    exit 1
fi
```

<div dir="rtl">

شرط اثبات مالتی‌پلکسینگ: اگر تعداد اتصالات قبل یا بعد برابر `1` نباشد، اسکریپت با خطا متوقف می‌شود.

---

## [5] بستن تونل، مرتب‌سازی لاگ و بررسی کپچر (خط‌های 69 تا 74)

</div>

```bash
# خط‌های 70 و 71
ssh -S "$control_socket" -O exit labuser@gpu-server
sleep 1
```

<div dir="rtl">

به پردازش master دستور خروج تمیز می‌دهد و یک ثانیه صبر می‌کند تا خط‌های پایانی لاگ و بسته‌های `FIN`/`ACK` ذخیره شوند.

</div>

```bash
# خط‌های 72 تا 74
format_mux_log
stop_tcpdump
verify_capture
```

<div dir="rtl">

سه تابع کمکی را از `part3_helpers.sh` صدا می‌زند:
- `format_mux_log`: هر ۱۲ سرتیتر را در `04_mux_verbose.log` درج می‌کند.
- `stop_tcpdump`: پردازش `tcpdump` را تمیز متوقف می‌کند.
- `verify_capture`: فایل کپچر را به `pcapng` تبدیل و با `tshark` اعتبارسنجی می‌کند.

---

# بخش دوم: توضیح خط‌به‌خط `part3_helpers.sh`

## `init_part3_env` (خط‌های 5 تا 17)

</div>

```bash
# خط‌های 5 تا 17
init_part3_env() {
    capture_file=/captures/part3/04_port_forwarding.pcapng
    response_file=/captures/part3/04_tunnel_http_response.html
    mux_log=/captures/part3/04_mux_verbose.log
    converted_file="${capture_file}.tmp"
    tcpdump_pid=
    tunnel_dir=$(mktemp -d /tmp/ssh-lab-tunnel.XXXXXX)
    control_socket="$tunnel_dir/control"

    trap cleanup EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
}
```

<div dir="rtl">

تمام مسیرهای خروجی، دایرکتوری موقت و خصوصی سوکت کنترلی (مجوز `700`) و `trap`های خروج/وقفه (`EXIT`، `INT`، `TERM`) را راه‌اندازی می‌کند تا حتی در صورت خطا یا `Ctrl+C` هیچ پردازش یا فایل موقتی باقی نماند.

---

## `cleanup` (خط‌های 19 تا 26)

</div>

```bash
# خط‌های 19 تا 26
cleanup() {
    if [[ -S "$control_socket" ]]; then
        ssh -S "$control_socket" -O exit labuser@gpu-server >/dev/null 2>&1 || true
    fi
    stop_tcpdump || true
    rm -f -- "$converted_file" "$control_socket"
    rmdir -- "$tunnel_dir"
}
```

<div dir="rtl">

در پایان اجرای اسکریپت، اگر سوکت هنوز فعال بود آن را با `-O exit` می‌بندد، `tcpdump` را متوقف می‌کند و فایل موقت، فایل سوکت و دایرکتوری موقت را پاک می‌کند.

---

## `stop_tcpdump` (خط‌های 28 تا 34)

</div>

```bash
# خط‌های 28 تا 34
stop_tcpdump() {
    if [[ -n "$tcpdump_pid" ]]; then
        kill -INT "$tcpdump_pid" 2>/dev/null || true
        wait "$tcpdump_pid" || true
        tcpdump_pid=
    fi
}
```

<div dir="rtl">

سیگنال `SIGINT` به `tcpdump` می‌فرستد تا بافرها را روی دیسک تخلیه کرده و فایل کپچر سالم بسته شود؛ سپس منتظر پایان کامل پردازش می‌ماند و متغیر `tcpdump_pid` را خالی می‌کند.

---

## `format_mux_log` (خط‌های 36 تا 58)

</div>

```bash
# خط‌های 36 تا 58
format_mux_log() {
    awk '
        !s1  && /^OpenSSH_/ { print "=== [1] SSH Client Init & TCP Connection ==="; s1=1 }
        !s2  && /^debug1: identity file / { print "\n=== [2] Checking Local Identity Files (Keys) ==="; s2=1 }
        !s3  && /^debug1: Local version string / { print "\n=== [3] Protocol Version Exchange & Compatibility ==="; s3=1 }
        !s4  && /^debug1: SSH2_MSG_KEXINIT sent/ { print "\n=== [4] Key Exchange (KEXINIT, Algorithm Negotiation & ECDH) ==="; s4=1 }
        !s5  && /^debug1: Server host key: / { print "\n=== [5] Server Host Key Verification (known_hosts) ==="; s5=1 }
        !s6  && /^debug1: ssh_packet_send2_wrapped: resetting send seqnr/ { print "\n=== [6] Switching to Encryption (NEWKEYS & EXT_INFO) ==="; s6=1 }
        !s7  && /^debug1: Authentications that can continue: / { print "\n=== [7] User Authentication (publickey -> keyboard-interactive -> password) ==="; s7=1 }
        !s8  && /^debug1: Local connections to LOCALHOST:8888/ { print "\n=== [8] Local Port Forwarding (-L 8888) & Control Socket Setup (-M -S) ==="; s8=1 }
        !s9  && /^debug1: Connection to port 8888 forwarding/ { print "\n=== [9] First Data Channel: direct-tcpip (curl -> 127.0.0.1:8888) ==="; s9=1 }
        /^=== \[11\] Second channel/ { in_s11=1 }
        in_s11 && /^debug1: multiplexing control connection/ {
            if (!s11_mux) {
                s11_mux=1
            } else if (!s12) {
                print "\n=== [12] Master Teardown (-O exit) & Final Stats ==="
                s12=1
            }
        }
        { print }
    ' "$mux_log" > "${mux_log}.tmp" && mv -f -- "${mux_log}.tmp" "$mux_log"
}
```

<div dir="rtl">

فایل خام `04_mux_verbose.log` را با `awk` می‌خواند و دقیقاً قبل از شروع هر فاز، سرتیتر `[1]` تا `[9]` و `[12]` را درج می‌کند (بخش‌های `[10]` و `[11]` از قبل در اسکریپت اصلی چاپ شده‌اند). نتیجه را در یک فایل موقت نوشته و جایگزین فایل اصلی می‌کند تا در هر بار اجرای مجدد، لاگ مرتب بماند.

---

## `verify_capture` (خط‌های 60 تا 78)

</div>

```bash
# خط‌های 61 و 62
    editcap -F pcapng "$capture_file" "$converted_file"
    mv -f -- "$converted_file" "$capture_file"
```

<div dir="rtl">

فایل خروجی `tcpdump` را به فرمت استاندارد `pcapng` تبدیل و جایگزین فایل اصلی می‌کند.

</div>

```bash
# خط‌های 65 تا 68
    encrypted_packets=$(tshark -r "$capture_file" -Y 'tcp.port == 22 && ssh && !ssh.protocol && !ssh.message_code' -V \
        | awk '/SSH Version 2 \(encryption:/ {count++} END {print count+0}')
    port_8888_packets=$(tshark -r "$capture_file" -Y 'tcp.port == 8888' -T fields -e frame.number | awk 'END {print NR+0}')
    http_packets=$(tshark -r "$capture_file" -Y http -T fields -e frame.number | awk 'END {print NR+0}')
```

<div dir="rtl">

سه عدد کلیدی را با `tshark` می‌شمارد:
1. تعداد بسته‌های رمز‌شدهٔ SSH روی پورت `22` (پس از `NEWKEYS`)
2. تعداد بسته‌های TCP پورت `8888` روی `eth0` (انتظار: `0`)
3. تعداد بسته‌های HTTP متن ساده روی `eth0` (انتظار: `0`)

</div>

```bash
# خط‌های 70 تا 77
    printf 'SSH encrypted packets on TCP port 22: %d\n' "$encrypted_packets"
    printf 'TCP port 8888 packets on eth0: %d\n' "$port_8888_packets"
    printf 'Plaintext HTTP packets on eth0: %d\n' "$http_packets"

    if (( encrypted_packets == 0 || port_8888_packets != 0 || http_packets != 0 )); then
        printf 'The capture did not demonstrate the expected encrypted tunnel traffic.\n' >&2
        exit 1
    fi
```

<div dir="rtl">

نتایج را چاپ می‌کند و اگر هیچ بستهٔ رمز‌شده‌ای ثبت نشده باشد یا کوچک‌ترین نشت پورت `8888` / HTTP خامی دیده شود، با خطا خارج می‌شود.

---

# بخش سوم: توضیح قسمت‌به‌قسمت و خط‌به‌خط `04_mux_verbose.log`

## بخش [1]: راه‌اندازی کلاینت SSH و برقراری اتصال TCP (خط‌های 1 تا 7)

</div>

```text
# خط 1
=== [1] SSH Client Init & TCP Connection ===
```

<div dir="rtl">

سرتیتر بخش اول (درج‌شده توسط `format_mux_log`).

</div>

```text
# خط 2
OpenSSH_9.2p1 Debian-2+deb12u10, OpenSSL 3.0.22 25 Aug 2026
```

<div dir="rtl">

نسخهٔ کلاینت `ssh` و کتابخانهٔ رمزنگاری `OpenSSL` روی کانتینر `ssh-client`.

</div>

```text
# خط 3
debug1: Reading configuration data /etc/ssh/ssh_config
```

<div dir="rtl">

کلاینت در حال خواندن تنظیمات سراسری SSH است.

</div>

```text
# خط 4
debug1: /etc/ssh/ssh_config line 19: include /etc/ssh/ssh_config.d/*.conf matched no files
```

<div dir="rtl">

خط ۱۹ فایل کانفیگ شامل دستور `include` است اما فایل اضافه‌ای در آن پوشه وجود ندارد.

</div>

```text
# خط 5
debug1: /etc/ssh/ssh_config line 21: Applying options for *
```

<div dir="rtl">

تنظیمات پیش‌فرض بلوک `Host *` برای همهٔ مقصدها اعمال می‌شود.

</div>

```text
# خط 6
debug1: Connecting to gpu-server [172.28.0.10] port 22.
```

<div dir="rtl">

نام `gpu-server` به آدرس `172.28.0.10` resolve شده و اتصال TCP به پورت `22` آغاز شده است.

</div>

```text
# خط 7
debug1: Connection established.
```

<div dir="rtl">

`TCP 3-way handshake` با موفقیت تمام شد؛ از این لحظه **یک اتصال TCP** بین کلاینت و سرور برقرار است.

---

## بخش [2]: بررسی فایل‌های کلید خصوصی محلی (خط‌های 9 تا 23)

</div>

```text
# خط 9
=== [2] Checking Local Identity Files (Keys) ===
```

<div dir="rtl">

سرتیتر بخش دوم.

</div>

```text
# خط‌های 10 تا 23
debug1: identity file /root/.ssh/id_rsa type -1
debug1: identity file /root/.ssh/id_rsa-cert type -1
debug1: identity file /root/.ssh/id_ecdsa type -1
debug1: identity file /root/.ssh/id_ecdsa-cert type -1
debug1: identity file /root/.ssh/id_ecdsa_sk type -1
debug1: identity file /root/.ssh/id_ecdsa_sk-cert type -1
debug1: identity file /root/.ssh/id_ed25519 type -1
debug1: identity file /root/.ssh/id_ed25519-cert type -1
debug1: identity file /root/.ssh/id_ed25519_sk type -1
debug1: identity file /root/.ssh/id_ed25519_sk-cert type -1
debug1: identity file /root/.ssh/id_xmss type -1
debug1: identity file /root/.ssh/id_xmss-cert type -1
debug1: identity file /root/.ssh/id_dsa type -1
debug1: identity file /root/.ssh/id_dsa-cert type -1
```

<div dir="rtl">

کلاینت همهٔ مسیرهای پیش‌فرض کلید خصوصی و گواهی (`-cert`) کاربر در `/root/.ssh/` را بررسی می‌کند. مقدار `type -1` یعنی هیچ‌کدام وجود ندارند؛ بنابراین در فاز احراز هویت به سراغ رمز عبور می‌رود.

---

## بخش [3]: تبادل نسخهٔ پروتکل و بررسی سازگاری (خط‌های 25 تا 32)

</div>

```text
# خط 25
=== [3] Protocol Version Exchange & Compatibility ===
```

<div dir="rtl">

سرتیتر بخش سوم.

</div>

```text
# خط 26
debug1: Local version string SSH-2.0-OpenSSH_9.2p1 Debian-2+deb12u10
```

<div dir="rtl">

نسخهٔ پروتکل و نرم‌افزار ارسالی از طرف **کلاینت**.

</div>

```text
# خط 27
debug1: Remote protocol version 2.0, remote software version OpenSSH_9.2p1 Debian-2+deb12u10
```

<div dir="rtl">

نسخهٔ پروتکل و نرم‌افزار دریافتی از طرف **سرور**.

</div>

```text
# خط 28
debug1: compat_banner: match: OpenSSH_9.2p1 Debian-2+deb12u10 pat OpenSSH* compat 0x04000000
```

<div dir="rtl">

تطبیق بنر سرور با الگوی `OpenSSH*` برای فعال‌سازی تنظیمات سازگاری OpenSSH.

</div>

```text
# خط 29
debug1: Authenticating to gpu-server:22 as 'labuser'
```

<div dir="rtl">

شروع اتصال و احراز هویت با نام کاربری `labuser` روی `gpu-server:22`.

</div>

```text
# خط‌های 30 تا 32
debug1: load_hostkeys: fopen /root/.ssh/known_hosts2: No such file or directory
debug1: load_hostkeys: fopen /etc/ssh/ssh_known_hosts: No such file or directory
debug1: load_hostkeys: fopen /etc/ssh/ssh_known_hosts2: No such file or directory
```

<div dir="rtl">

فایل‌های اختیاری/سراسری `known_hosts` وجود ندارند؛ پس فقط از `/root/.ssh/known_hosts` استفاده می‌شود.

---

## بخش [4]: تبادل کلید — KEXINIT و ECDH (خط‌های 34 تا 42)

</div>

```text
# خط 34
=== [4] Key Exchange (KEXINIT, Algorithm Negotiation & ECDH) ===
```

<div dir="rtl">

سرتیتر بخش چهارم.

</div>

```text
# خط 35
debug1: SSH2_MSG_KEXINIT sent
```

<div dir="rtl">

کلاینت فهرست الگوریتم‌های پیشنهادی خود را ارسال کرد.

</div>

```text
# خط 36
debug1: SSH2_MSG_KEXINIT received
```

<div dir="rtl">

کلاینت فهرست الگوریتم‌های پیشنهادی سرور را دریافت کرد.

</div>

```text
# خط 37
debug1: kex: algorithm: curve25519-sha256
```

<div dir="rtl">

توافق روی تبادل کلید موقت **Curve25519 + SHA-256** (دارای Perfect Forward Secrecy).

</div>

```text
# خط 38
debug1: kex: host key algorithm: ssh-ed25519
```

<div dir="rtl">

توافق روی الگوریتم کلید میزبان و امضای هویت سرور: **Ed25519**.

</div>

```text
# خط 39
debug1: kex: server->client cipher: chacha20-poly1305@openssh.com MAC: <implicit> compression: none
```

<div dir="rtl">

توافق رمزنگاری جهت سرور به کلاینت با الگوریتم AEAD از نوع `chacha20-poly1305@openssh.com` (MAC داخلی) و بدون فشرده‌سازی.

</div>

```text
# خط 40
debug1: kex: client->server cipher: chacha20-poly1305@openssh.com MAC: <implicit> compression: none
```

<div dir="rtl">

همان الگوریتم برای جهت کلاینت به سرور نیز توافق شد.

</div>

```text
# خط 41
debug1: expecting SSH2_MSG_KEX_ECDH_REPLY
```

<div dir="rtl">

کلاینت منتظر پاسخ ECDH سرور است.

</div>

```text
# خط 42
debug1: SSH2_MSG_KEX_ECDH_REPLY received
```

<div dir="rtl">

پاسخ ECDH سرور (شامل کلید عمومی سرور، کلید موقت ECDH و امضای تبادل کلید) دریافت شد.

---

## بخش [5]: راستی‌آزمایی کلید میزبان سرور (خط‌های 44 تا 50)

</div>

```text
# خط 44
=== [5] Server Host Key Verification (known_hosts) ===
```

<div dir="rtl">

سرتیتر بخش پنجم.

</div>

```text
# خط 45
debug1: Server host key: ssh-ed25519 SHA256:JGjjXgdO8tU1yFzWrTT/Q2uLroxw2ixUldi5wyTfhZo
```

<div dir="rtl">

اثرانگشت SHA-256 کلید میزبان `Ed25519` ارائه‌شده توسط سرور.

</div>

```text
# خط‌های 46 تا 48
debug1: load_hostkeys: fopen /root/.ssh/known_hosts2: No such file or directory
debug1: load_hostkeys: fopen /etc/ssh/ssh_known_hosts: No such file or directory
debug1: load_hostkeys: fopen /etc/ssh/ssh_known_hosts2: No such file or directory
```

<div dir="rtl">

بررسی مجدد فایل‌های اختیاری/سراسری `known_hosts` که موجود نیستند.

</div>

```text
# خط 49
debug1: Host 'gpu-server' is known and matches the ED25519 host key.
```

<div dir="rtl">

کلید میزبان سرور با کلید ذخیره‌شده مطابقت کامل دارد (جلوگیری از حملهٔ MITM).

</div>

```text
# خط 50
debug1: Found key in /root/.ssh/known_hosts:1
```

<div dir="rtl">

این کلید در سطر `1` فایل `/root/.ssh/known_hosts` پیدا شد.

---

## بخش [6]: رفتن به حالت رمز‌شده — NEWKEYS و EXT_INFO (خط‌های 52 تا 70)

</div>

```text
# خط 52
=== [6] Switching to Encryption (NEWKEYS & EXT_INFO) ===
```

<div dir="rtl">

سرتیتر بخش ششم.

</div>

```text
# خط 53
debug1: ssh_packet_send2_wrapped: resetting send seqnr 3
```

<div dir="rtl">

شمارندهٔ توالی بسته‌های ارسالی (`seqnr`) هنگام ارسال `NEWKEYS` بازنشانی می‌شود.

</div>

```text
# خط 54
debug1: rekey out after 134217728 blocks
```

<div dir="rtl">

آستانهٔ تبادل کلید مجدد (rekey) برای ترافیک خروجی.

</div>

```text
# خط 55
debug1: SSH2_MSG_NEWKEYS sent
```

<div dir="rtl">

کلاینت اعلام کرد از بستهٔ بعدی با کلید نشست رمزنگاری می‌کند.

</div>

```text
# خط 56
debug1: expecting SSH2_MSG_NEWKEYS
```

<div dir="rtl">

کلاینت منتظر تأیید `NEWKEYS` از سرور است.

</div>

```text
# خط 57
debug1: ssh_packet_read_poll2: resetting read seqnr 3
```

<div dir="rtl">

شمارندهٔ توالی بسته‌های دریافتی (`seqnr`) هنگام دریافت `NEWKEYS` بازنشانی می‌شود.

</div>

```text
# خط 58
debug1: SSH2_MSG_NEWKEYS received
```

<div dir="rtl">

سرور هم وارد حالت رمزنگاری شد. **از این خط به بعد کل ترافیک SSH کاملاً رمز‌شده است.**

</div>

```text
# خط 59
debug1: rekey in after 134217728 blocks
```

<div dir="rtl">

آستانهٔ rekey برای ترافیک ورودی.

</div>

```text
# خط‌های 60 تا 66
debug1: Will attempt key: /root/.ssh/id_rsa 
debug1: Will attempt key: /root/.ssh/id_ecdsa 
debug1: Will attempt key: /root/.ssh/id_ecdsa_sk 
debug1: Will attempt key: /root/.ssh/id_ed25519 
debug1: Will attempt key: /root/.ssh/id_ed25519_sk 
debug1: Will attempt key: /root/.ssh/id_xmss 
debug1: Will attempt key: /root/.ssh/id_dsa 
```

<div dir="rtl">

مسیرهای کلید خصوصی که کلاینت برای فاز احراز هویت در نظر می‌گیرد (هیچ‌کدام موجود نیستند).

</div>

```text
# خط 67
debug1: SSH2_MSG_EXT_INFO received
```

<div dir="rtl">

پیام اطلاعات تکمیلی RFC 8308 (بعد از `NEWKEYS` و به‌صورت رمز‌شده) از سرور دریافت شد.

</div>

```text
# خط 68
debug1: kex_input_ext_info: server-sig-algs=<ssh-ed25519,sk-ssh-ed25519@openssh.com,ecdsa-sha2-nistp256,ecdsa-sha2-nistp384,ecdsa-sha2-nistp521,sk-ecdsa-sha2-nistp256@openssh.com,webauthn-sk-ecdsa-sha2-nistp256@openssh.com,ssh-dss,ssh-rsa,rsa-sha2-256,rsa-sha2-512>
```

<div dir="rtl">

الگوریتم‌های امضایی پشتیبانی‌شده توسط سرور برای احراز هویت کلید عمومی.

</div>

```text
# خط 69
debug1: kex_input_ext_info: publickey-hostbound@openssh.com=<0>
```

<div dir="rtl">

پشتیبانی سرور از افزونهٔ امنیتی `publickey-hostbound`.

</div>

```text
# خط 70
debug1: SSH2_MSG_SERVICE_ACCEPT received
```

<div dir="rtl">

سرور درخواست شروع سرویس `ssh-userauth` (احراز هویت کاربر) را پذیرفت.

---

## بخش [7]: احراز هویت کاربر (خط‌های 72 تا 85)

</div>

```text
# خط 72
=== [7] User Authentication (publickey -> keyboard-interactive -> password) ===
```

<div dir="rtl">

سرتیتر بخش هفتم.

</div>

```text
# خط 73
debug1: Authentications that can continue: publickey,password,keyboard-interactive
```

<div dir="rtl">

سرور سه روش احراز هویت مجاز را اعلام می‌کند.

</div>

```text
# خط 74
debug1: Next authentication method: publickey
```

<div dir="rtl">

کلاینت ابتدا روش کلید عمومی (`publickey`) را امتحان می‌کند.

</div>

```text
# خط‌های 75 تا 81
debug1: Trying private key: /root/.ssh/id_rsa
debug1: Trying private key: /root/.ssh/id_ecdsa
debug1: Trying private key: /root/.ssh/id_ecdsa_sk
debug1: Trying private key: /root/.ssh/id_ed25519
debug1: Trying private key: /root/.ssh/id_ed25519_sk
debug1: Trying private key: /root/.ssh/id_xmss
debug1: Trying private key: /root/.ssh/id_dsa
```

<div dir="rtl">

تلاش برای استفاده از ۷ کلید خصوصی پیش‌فرض؛ چون فایلی نیست ناموفق می‌شود.

</div>

```text
# خط 82
debug1: Next authentication method: keyboard-interactive
```

<div dir="rtl">

کلاینت روش `keyboard-interactive` را امتحان می‌کند.

</div>

```text
# خط 83
debug1: Authentications that can continue: publickey,password,keyboard-interactive
```

<div dir="rtl">

سرور همچنان منتظر احراز هویت موفق است.

</div>

```text
# خط 84
debug1: Next authentication method: password
```

<div dir="rtl">

کلاینت به روش رمز عبور (`password`) می‌رود و `sshpass` رمز `labpass` را وارد می‌کند.

</div>

```text
# خط 85
Authenticated to gpu-server ([172.28.0.10]:22) using "password".
```

<div dir="rtl">

احراز هویت با موفقیت انجام شد و لایهٔ **Connection Protocol (RFC 4254)** آمادهٔ باز کردن کانال‌ها است.

---

## بخش [8]: فعال‌سازی Local Port Forwarding و Control Socket (خط‌های 87 تا 102)

</div>

```text
# خط 87
=== [8] Local Port Forwarding (-L 8888) & Control Socket Setup (-M -S) ===
```

<div dir="rtl">

سرتیتر بخش هشتم.

</div>

```text
# خط 88
debug1: Local connections to LOCALHOST:8888 forwarded to remote address 127.0.0.1:8888
```

<div dir="rtl">

تنظیم `-L 8888:127.0.0.1:8888` ثبت شد: اتصالات محلی پورت `8888` کلاینت به `127.0.0.1:8888` **در سمت سرور** فوروارد می‌شوند.

</div>

```text
# خط 89
debug1: Local forwarding listening on ::1 port 8888.
```

<div dir="rtl">

لیسنر فورواردینگ روی IPv6 loopback (`::1:8888`) شروع به شنود کرد.

</div>

```text
# خط 90
debug1: channel 0: new port-listener [port listener] (inactive timeout: 0)
```

<div dir="rtl">

**کانال 0** برای شنود پورت `8888` روی IPv6 ایجاد شد.

</div>

```text
# خط 91
debug1: Local forwarding listening on 127.0.0.1 port 8888.
```

<div dir="rtl">

لیسنر فورواردینگ روی IPv4 loopback (`127.0.0.1:8888`) شروع به شنود کرد.

</div>

```text
# خط 92
debug1: channel 1: new port-listener [port listener] (inactive timeout: 0)
```

<div dir="rtl">

**کانال 1** برای شنود پورت `8888` روی IPv4 ایجاد شد.

</div>

```text
# خط 93
debug1: setting up multiplex master socket
```

<div dir="rtl">

شروع ساخت Unix Domain Socket کنترلی برای حالت Master (`-M` و `-S`).

</div>

```text
# خط 94
debug1: channel 2: new mux listener [/tmp/ssh-lab-tunnel.XXXXXX/control] (inactive timeout: 0)
```

<div dir="rtl">

**کانال 2** برای شنود روی سوکت کنترلی ایجاد شد تا دستورهای `ssh` بعدی بتوانند به این master وصل شوند.

</div>

```text
# خط 95
debug1: forking to background
```

<div dir="rtl">

به‌خاطر `-f`، پردازش master به پس‌زمینه می‌رود.

</div>

```text
# خط 96
debug1: Entering interactive session.
```

<div dir="rtl">

ورود به حلقهٔ اصلی مدیریت کانال‌ها (با اینکه `-N` باعث می‌شود شل تعاملی باز نشود).

</div>

```text
# خط 97
debug1: pledge: id
```

<div dir="rtl">

اعمال محدودیت‌های دسترسی سیستمی (sandbox سبک OpenSSH).

</div>

```text
# خط 98
debug1: client_input_global_request: rtype hostkeys-00@openssh.com want_reply 0
```

<div dir="rtl">

سرور فهرست کامل کلیدهای میزبان خودش را برای بررسی/به‌روزرسانی `known_hosts` ارسال می‌کند.

</div>

```text
# خط‌های 99 تا 101
debug1: client_input_hostkeys: searching /root/.ssh/known_hosts for gpu-server / (none)
debug1: client_input_hostkeys: searching /root/.ssh/known_hosts2 for gpu-server / (none)
debug1: client_input_hostkeys: hostkeys file /root/.ssh/known_hosts2 does not exist
```

<div dir="rtl">

بررسی فایل‌های `known_hosts` محلی برای مقایسه با کلیدهای دریافتی از سرور.

</div>

```text
# خط 102
debug1: client_input_hostkeys: no new or deprecated keys from server
```

<div dir="rtl">

کلید جدید یا منقضی‌شده‌ای وجود ندارد؛ پس `known_hosts` تغییر نمی‌کند.

---

## بخش [9]: اولین کانال داده — `direct-tcpip` (خط‌های 104 تا 107)

</div>

```text
# خط 104
=== [9] First Data Channel: direct-tcpip (curl -> 127.0.0.1:8888) ===
```

<div dir="rtl">

سرتیتر بخش نهم.

</div>

```text
# خط 105
debug1: Connection to port 8888 forwarding to 127.0.0.1 port 8888 requested.
```

<div dir="rtl">

درخواست `curl http://127.0.0.1:8888` به لیسنر محلی رسید و فوروارد به `127.0.0.1:8888` سرور درخواست شد.

</div>

```text
# خط 106
debug1: channel 3: new direct-tcpip [direct-tcpip] (inactive timeout: 0)
```

<div dir="rtl">

پردازش master **کانال 3** از نوع `direct-tcpip` را روی همان اتصال TCP `22` موجود باز کرد.

</div>

```text
# خط 107
debug1: channel 3: free: direct-tcpip: listening port 8888 for 127.0.0.1 port 8888, connect from 127.0.0.1 port <ephemeral> to 127.0.0.1 port 8888, nchannels 4
```

<div dir="rtl">

پس از تحویل کامل پاسخ HTML، کانال 3 آزاد شد (در لحظهٔ اوج ۴ کانال فعال وجود داشت: `0`، `1`، `2` و `3`).

---

## بخش [10]: متادیتای سوکت کنترلی و دستور `-O check` (خط‌های 109 تا 117)

</div>

```text
# خط 109
=== [10] Control socket metadata ===
```

<div dir="rtl">

سرتیتر بخش دهم (چاپ‌شده توسط اسکریپت اصلی).

</div>

```text
# خط‌های 110 تا 113
total 8
drwx------ 2 root root 4096 ... .
drwxrwxrwt 1 root root 4096 ... ..
srw------- 1 root root    0 ... control
```

<div dir="rtl">

خروجی `ls -la "$tunnel_dir"`؛ نشان می‌دهد دایرکتوری دارای مجوز `700` و فایل سوکت دارای مجوز `600` (`s` = socket) و متعلق به `root` است.

</div>

```text
# خط 114
debug1: multiplexing control connection
```

<div dir="rtl">

دستور `ssh -S "$control_socket" -O check` به سوکت کنترلی متصل شد.

</div>

```text
# خط 115
debug1: channel 3: new mux-control [mux-control] (inactive timeout: 0)
```

<div dir="rtl">

کانال کنترلی موقت `mux-control` برای بررسی وضعیت master باز شد.

</div>

```text
# خط 116
Master running (pid=<PID>)
```

<div dir="rtl">

پاسخ master: زنده است و با PID نمایش‌داده‌شده اجرا می‌شود.

</div>

```text
# خط 117
debug1: channel 3: free: mux-control, nchannels 4
```

<div dir="rtl">

کانال کنترلی پس از پاسخ آزاد شد.

---

## بخش [11]: دومین کانال — `session` (خط‌های 119 تا 131)

</div>

```text
# خط 119
=== [11] Second channel (session) verbose log ===
```

<div dir="rtl">

سرتیتر بخش یازدهم (چاپ‌شده توسط اسکریپت اصلی).

</div>

```text
# خط‌های 120 تا 123
OpenSSH_9.2p1 Debian-2+deb12u10, OpenSSL 3.0.22 25 Aug 2026
debug1: Reading configuration data /etc/ssh/ssh_config
debug1: /etc/ssh/ssh_config line 19: include /etc/ssh/ssh_config.d/*.conf matched no files
debug1: /etc/ssh/ssh_config line 21: Applying options for *
```

<div dir="rtl">

کلاینت `ssh` دوم شروع به کار کرده و فقط تنظیمات محلی را می‌خواند. **هیچ `Connecting`، `KEXINIT`، `NEWKEYS` یا احراز هویتی وجود ندارد!**

</div>

```text
# خط 124
debug1: multiplexing control connection
```

<div dir="rtl">

کلاینت دوم به‌جای اتصال TCP جدید، مستقیماً به **Unix Control Socket** وصل می‌شود.

</div>

```text
# خط 125
debug1: channel 3: new mux-control [mux-control] (inactive timeout: 0)
```

<div dir="rtl">

master یک کانال `mux-control` برای دریافت درخواست کلاینت دوم باز می‌کند.

</div>

```text
# خط 126
debug1: channel 4: new session [client-session] (inactive timeout: 0)
```

<div dir="rtl">

**مدرک طلایی مالتی‌پلکسینگ:** master روی همان اتصال TCP `22` موجود، یک کانال منطقی مستقل (`channel 4: client-session`) ایجاد می‌کند.

</div>

```text
# خط 127
debug1: Sending command: whoami && hostname
```

<div dir="rtl">

دستور `whoami && hostname` روی کانال `4` ارسال می‌شود.

</div>

```text
# خط 128
debug1: mux_client_request_session: master session id: 4
```

<div dir="rtl">

کلاینت دوم تأیید می‌کند که نشست او با شناسهٔ `4` در master ثبت شده است.

</div>

```text
# خط 129
debug1: client_input_channel_req: channel 4 rtype exit-status reply 0
```

<div dir="rtl">

سرور وضعیت خروج (`exit-status`) دستور را روی همان کانال `4` برگرداند.

</div>

```text
# خط 130
debug1: channel 4: free: client-session, nchannels 5
```

<div dir="rtl">

کانال `4` آزاد شد؛ در لحظهٔ اوج ۵ کانال هم‌زمان وجود داشت (`0`، `1`، `2`، `3`، `4`).

</div>

```text
# خط 131
debug1: channel 3: free: mux-control, nchannels 4
```

<div dir="rtl">

کانال کنترلی `3` نیز پس از پایان کار کلاینت دوم آزاد شد.

---

## بخش [12]: بستن master با `-O exit` و آمار نهایی (خط‌های 133 تا 142)

</div>

```text
# خط 133
=== [12] Master Teardown (-O exit) & Final Stats ===
```

<div dir="rtl">

سرتیتر بخش دوازدهم (درج‌شده توسط `format_mux_log`).

</div>

```text
# خط 134
debug1: multiplexing control connection
```

<div dir="rtl">

اسکریپت با `ssh -S "$control_socket" -O exit` به سوکت کنترلی متصل شد.

</div>

```text
# خط 135
debug1: channel 3: new mux-control [mux-control] (inactive timeout: 0)
```

<div dir="rtl">

کانال `mux-control` برای دریافت دستور خروج master باز شد.

</div>

```text
# خط 136
debug1: channel 0: free: port listener, nchannels 4
```

<div dir="rtl">

لیسنر پورت `8888` روی IPv6 (`::1`) بسته شد.

</div>

```text
# خط 137
debug1: channel 1: free: port listener, nchannels 3
```

<div dir="rtl">

لیسنر پورت `8888` روی IPv4 (`127.0.0.1`) بسته شد.

</div>

```text
# خط 138
debug1: channel 2: free: /tmp/ssh-lab-tunnel.XXXXXX/control, nchannels 2
```

<div dir="rtl">

لیسنر Unix Domain Socket کنترلی بسته و آزاد شد.

</div>

```text
# خط 139
debug1: channel 3: free: mux-control, nchannels 1
```

<div dir="rtl">

آخرین کانال کنترلی نیز آزاد شد.

</div>

```text
# خط 140
Transferred: sent <bytes>, received <bytes> bytes, in <seconds> seconds
```

<div dir="rtl">

آمار کل دادهٔ ارسال و دریافت‌شده روی این یک اتصال TCP در طول عمر تونل.

</div>

```text
# خط 141
Bytes per second: sent <bps>, received <bps>
```

<div dir="rtl">

میانگین سرعت انتقال داده در هر ثانیه.

</div>

```text
# خط 142
debug1: Exit status -1
```

<div dir="rtl">

خروج تمیز پردازش master پس از دریافت دستور `-O exit` (چون هیچ دستور مستقیمی روی خود master اجرا نشده بود).

</div>
