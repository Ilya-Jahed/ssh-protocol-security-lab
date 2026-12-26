---
marp: true
theme: default
paginate: true
size: 16:9
backgroundColor: "#f8fafc"
color: "#1e293b"
style: |
  @import url('https://fonts.googleapis.com/css2?family=Vazirmatn:wght@300;400;500;700;800&family=JetBrains+Mono:wght@400;600&display=swap');

  section {
    direction: rtl;
    text-align: right;
    font-family: 'Vazirmatn', sans-serif;
    padding: 58px 72px 58px 72px;
    background: #f8fafc;
    color: #1e293b;
    display: flex;
    flex-direction: column;
    justify-content: flex-start;
    font-size: 23px;
    line-height: 1.65;
  }

  section::after {
    font-family: 'Vazirmatn', sans-serif;
    font-size: 13px;
    color: #94a3b8;
    bottom: 24px;
    left: 36px;
    right: auto;
  }

  h1, h2, h3, h4 {
    font-family: 'Vazirmatn', sans-serif;
    color: #0f172a;
    margin: 0;
  }

  h1 {
    font-size: 2.1em;
    font-weight: 800;
    line-height: 1.3;
  }

  h2 {
    font-size: 1.36em;
    font-weight: 700;
    color: #0f172a;
    padding-bottom: 12px;
    margin-bottom: 24px;
    border-bottom: 2px solid #e2e8f0;
    position: relative;
  }

  h2::after {
    content: "";
    position: absolute;
    right: 0;
    bottom: -2px;
    width: 90px;
    height: 3px;
    background: #2563eb;
    border-radius: 2px;
  }

  h3 {
    font-size: 1em;
    font-weight: 700;
    color: #1e40af;
    margin-bottom: 8px;
  }

  p {
    font-size: 0.85em;
    margin: 0 0 12px 0;
    color: #334155;
  }

  ul, ol {
    font-size: 0.83em;
    margin: 6px 0 12px 0;
    padding-right: 22px;
    color: #334155;
  }

  li {
    margin-bottom: 8px;
  }

  strong {
    color: #0f172a;
    font-weight: 700;
  }

  code {
    direction: ltr;
    unicode-bidi: isolate;
    display: inline-block;
    font-family: 'JetBrains Mono', monospace;
    background: #e2e8f0;
    color: #0f172a;
    padding: 1px 7px;
    border-radius: 5px;
    font-size: 0.78em;
    font-weight: 600;
    line-height: 1.45;
  }

  pre {
    direction: ltr;
    text-align: left;
    background: #0f172a;
    color: #e2e8f0;
    border-radius: 10px;
    padding: 16px 20px;
    margin: 12px 0;
    font-size: 0.72em;
    line-height: 1.6;
    box-shadow: 0 4px 14px rgba(15, 23, 42, 0.08);
    border: none;
  }

  pre code {
    background: transparent;
    color: #e2e8f0;
    padding: 0;
    font-weight: 400;
    font-size: 1em;
    border: none;
  }

  /* Fix Marp default theme's display:block & white-row overrides */
  table {
    display: table !important;
    width: 100% !important;
    table-layout: auto;
    border-collapse: separate;
    border-spacing: 0;
    font-size: 0.74em;
    margin: 10px 0 18px 0;
    border-radius: 10px;
    overflow: hidden;
    border: 1px solid #cbd5e1;
    background: #ffffff;
    box-shadow: 0 2px 10px rgba(15, 23, 42, 0.04);
  }

  table thead,
  table tbody {
    width: 100%;
  }

  table th {
    background: #1e293b !important;
    color: #f8fafc !important;
    font-weight: 700;
    padding: 12px 16px;
    text-align: right;
    border: none;
    border-bottom: 2px solid #2563eb;
    white-space: nowrap;
  }

  table tr,
  table tr:nth-child(odd),
  table tr:nth-child(even) {
    background: transparent !important;
  }

  table td {
    padding: 12px 16px;
    color: #1e293b !important;
    border: none;
    border-bottom: 1px solid #e2e8f0;
    vertical-align: middle;
    line-height: 1.55;
    text-align: right;
  }

  table tr:nth-child(odd) td {
    background: #ffffff !important;
  }

  table tr:nth-child(even) td {
    background: #f1f5f9 !important;
  }

  table tr:last-child td {
    border-bottom: none;
  }

  blockquote {
    border: none;
    border-right: 4px solid #2563eb;
    background: #eff6ff;
    color: #1e3a8a;
    padding: 13px 18px;
    border-radius: 8px;
    margin: 16px 0 0 0;
    font-size: 0.8em;
    line-height: 1.6;
  }

  blockquote strong {
    color: #1e3a8a;
  }

  /* Layout helpers */
  .cols {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 24px;
    align-items: stretch;
  }

  .cols-img {
    display: grid;
    grid-template-columns: 1.08fr 0.92fr;
    gap: 26px;
    align-items: center;
  }

  .card {
    background: #ffffff;
    border: 1px solid #e2e8f0;
    border-radius: 12px;
    padding: 18px 20px;
    box-shadow: 0 2px 10px rgba(15, 23, 42, 0.04);
  }

  .card-blue {
    background: #eff6ff;
    border: 1px solid #bfdbfe;
    border-radius: 12px;
    padding: 18px 20px;
  }

  .card-teal {
    background: #f0fdfa;
    border: 1px solid #99f6e4;
    border-radius: 12px;
    padding: 18px 20px;
  }

  .card-rose {
    background: #fff1f2;
    border: 1px solid #fecdd3;
    border-radius: 12px;
    padding: 18px 20px;
  }

  .badge {
    display: inline-block;
    background: #dbeafe;
    color: #1d4ed8;
    font-weight: 700;
    padding: 4px 14px;
    border-radius: 999px;
    font-size: 0.72em;
    margin-bottom: 14px;
  }

  .badge-teal {
    background: #ccfbf1;
    color: #0f766e;
  }

  .ok { color: #0f766e; font-weight: 700; }
  .bad { color: #be123c; font-weight: 700; }
  .muted { color: #64748b; font-size: 0.73em; }

  /* Diagram images from pictures/ */
  .diagram-box {
    background: #ffffff;
    border: 1px solid #e2e8f0;
    border-radius: 12px;
    padding: 12px;
    box-shadow: 0 2px 12px rgba(15, 23, 42, 0.05);
    display: flex;
    justify-content: center;
    align-items: center;
  }

  .diagram-box img {
    display: block;
    max-width: 100%;
    max-height: 410px;
    object-fit: contain;
    border: none;
    box-shadow: none;
    margin: 0;
  }

  /* Full-width dark sequence diagram on Slide 5 */
  .seq-box {
    display: flex;
    justify-content: center;
    align-items: center;
    padding: 0;
    margin: 0;
  }

  .seq-box img {
    display: block;
    height: 495px;
    width: auto;
    max-width: 100%;
    object-fit: contain;
    border: none;
    border-radius: 12px;
    box-shadow: 0 6px 20px rgba(15, 23, 42, 0.16);
    margin: 0 auto;
  }

  .seq-cap {
    color: #64748b;
    font-size: 0.72em;
    text-align: center;
    margin: 12px 0 0 0;
  }

  .lead-meta {
    font-size: 0.72em;
    margin-top: 18px;
    color: #cbd5e1;
  }

  .hero-card {
    background: #ffffff;
    border-radius: 16px;
    padding: 16px 26px;
    margin: 18px auto 6px auto;
    box-shadow: 0 14px 36px rgba(0, 0, 0, 0.28);
    display: inline-flex;
    justify-content: center;
    align-items: center;
    max-width: 92%;
  }

  .hero-card img {
    display: block;
    height: 255px;
    width: auto;
    max-width: 100%;
    object-fit: contain;
    border: none;
    margin: 0;
  }

  .demo-note {
    font-size: 0.78em;
    margin-top: 22px;
    opacity: 0.9;
  }

  .mb-sm { margin-bottom: 14px; }
  .mt-xs { margin-top: 4px; }
  .no-mb { margin-bottom: 0; }

  /* Visual CSS flow diagram */
  .flow {
    direction: ltr;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 10px;
    background: #ffffff;
    border: 1px solid #e2e8f0;
    border-radius: 14px;
    padding: 24px 20px;
    margin: 14px 0 18px 0;
    box-shadow: 0 2px 12px rgba(15, 23, 42, 0.04);
  }

  .node {
    flex: 1;
    background: #f8fafc;
    border: 2px solid #cbd5e1;
    border-radius: 10px;
    padding: 14px 10px;
    text-align: center;
    direction: rtl;
  }

  .node-primary {
    background: #eff6ff;
    border-color: #2563eb;
  }

  .node-secure {
    background: #f0fdfa;
    border-color: #0f766e;
  }

  .node-title {
    font-weight: 700;
    font-size: 0.76em;
    color: #0f172a;
    margin-bottom: 4px;
  }

  .node-sub {
    direction: ltr;
    font-family: 'JetBrains Mono', monospace;
    font-size: 0.6em;
    color: #475569;
  }

  .node-sub-fa {
    direction: rtl;
    font-family: 'Vazirmatn', sans-serif;
    font-size: 0.64em;
    color: #475569;
  }

  .arrow-box {
    display: flex;
    flex-direction: column;
    align-items: center;
    min-width: 92px;
    text-align: center;
  }

  .arrow-label {
    direction: rtl;
    font-size: 0.56em;
    font-weight: 700;
    color: #475569;
    margin-bottom: 4px;
    white-space: nowrap;
  }

  .arrow-label-secure {
    color: #0f766e;
  }

  .arrow-line {
    font-size: 1.1em;
    font-weight: 700;
    color: #64748b;
    line-height: 1;
  }

  .arrow-line-secure {
    color: #0f766e;
  }

  .zone-labels {
    direction: ltr;
    display: grid;
    grid-template-columns: 2fr 1.2fr 2fr;
    gap: 10px;
    text-align: center;
    font-size: 0.64em;
    font-weight: 700;
    margin-bottom: 6px;
  }

  .zone-pill {
    padding: 4px 10px;
    border-radius: 999px;
  }

  .zone-lo {
    background: #f1f5f9;
    color: #475569;
  }

  .zone-eth {
    background: #ccfbf1;
    color: #0f766e;
  }

  /* Title slide & demo section slides */
  section.lead {
    justify-content: center;
    align-items: center;
    text-align: center;
    background: linear-gradient(135deg, #0f172a 0%, #1e3a8a 100%) !important;
    background-color: #0f172a !important;
    color: #f8fafc !important;
    padding: 64px 84px;
  }

  section.lead h1 {
    color: #ffffff !important;
    font-size: 1.85em;
    margin-bottom: 10px;
  }

  section.lead h2 {
    color: #ffffff !important;
    border: none;
    margin-bottom: 12px;
    font-size: 1.9em;
  }

  section.lead h2::after {
    display: none;
  }

  section.lead p {
    color: #cbd5e1 !important;
    font-size: 0.96em;
  }

  section.lead .badge {
    background: rgba(255, 255, 255, 0.14);
    color: #93c5fd;
    border: 1px solid rgba(147, 197, 253, 0.35);
  }

  section.lead code {
    background: rgba(255, 255, 255, 0.15);
    color: #e0f2fe;
  }

  section.lead .divider {
    width: 84px;
    height: 4px;
    background: #38bdf8;
    border-radius: 2px;
    margin: 18px auto 22px auto;
  }

  section.lead::after {
    display: none;
  }

  section.demo-title {
    justify-content: center;
    align-items: center;
    text-align: center;
    background: linear-gradient(135deg, #0f766e 0%, #1e3a8a 100%) !important;
    background-color: #0f766e !important;
    color: #ffffff !important;
    padding: 64px 84px;
  }

  section.demo-title h1 {
    color: #ffffff !important;
    font-size: 2em;
    margin-bottom: 14px;
  }

  section.demo-title p {
    color: #e0f2fe !important;
    font-size: 0.94em;
  }

  section.demo-title .badge {
    background: rgba(255, 255, 255, 0.18);
    color: #ffffff;
    border: 1px solid rgba(255, 255, 255, 0.3);
  }

  section.demo-title code {
    background: rgba(0, 0, 0, 0.25);
    color: #ffffff;
  }

  section.demo-title::after {
    display: none;
  }
---

<!-- _class: lead -->
<!-- _backgroundColor: #0f172a -->
<!-- _paginate: false -->

<span class="badge">آزمایشگاه امنیت پروتکل SSH — بخش سوم</span>

# SSH Channel Multiplexing<br>و Local Port Forwarding

<div class="hero-card">
  <img src="assets/tunnel_overview.png" alt="SSH Tunnel Overview">
</div>

---

## ۱. جایگاه بخش سوم در کل پروژه

| بخش | لایه / موضوع | دستاورد اصلی |
| --- | --- | --- |
| **بخش ۱** | Transport & Handshake | رمزنگاری با `curve25519-sha256` و `chacha20-poly1305@openssh.com` |
| **بخش ۲** | Auth & Host Identity | اثبات هویت کاربر (`PK_OK`) و جلوگیری از MITM (`known_hosts`) |
| **بخش ۳** | **Connection Layer** | **مالتی‌پلکسینگ کانال‌ها و تونل‌زنی امن روی یک اتصال `TCP 22`** |

<blockquote>
  <strong>هدف بخش سوم:</strong> بدون باز کردن پورت <code>8888</code> روی شبکه، از کلاینت به داشبورد داخلی سرور (<code>127.0.0.1:8888</code>) دسترسی بگیریم و با Wireshark ثابت کنیم هیچ بستهٔ HTTP خام یا ترافیک پورت <code>8888</code> روی <code>eth0</code> عبور نمی‌کند.
</blockquote>

---

## ۲. SSH Channel Multiplexing چیست؟ (RFC 4254)

<div class="cols">
  <div class="card-rose">
    <h3><span class="bad">بدون Multiplexing</span></h3>
    <p>شبیه <strong>تماس تلفنی جداگانه</strong> برای هر دستور:</p>
    <ul>
      <li>هر بار <code>TCP 3-way handshake</code></li>
      <li>هر بار تبادل کلید (<code>KEX</code>) و احراز هویت</li>
      <li>تأخیر بیشتر و مصرف بالاتر منابع</li>
    </ul>
  </div>
  <div class="card-teal">
    <h3><span class="ok">با Multiplexing</span></h3>
    <p>شبیه <strong>تماس کنفرانسی</strong> روی یک خط رمز‌شده:</p>
    <ul>
      <li>یک اتصال مادر (<strong>Master Connection</strong>)</li>
      <li>چند کانال مستقل با <code>Channel ID</code> یکتا</li>
      <li>کنترل جریان (<code>Window</code>) مستقل برای هر کانال</li>
    </ul>
  </div>
</div>

<blockquote>
  <strong>در این آزمایشگاه:</strong> هم تونل HTTP (کانال <code>direct-tcpip</code>) و هم اجرای دستور راه‌دور (کانال <code>session</code>) هم‌زمان از روی <strong>یک اتصال رمز‌شدهٔ <code>TCP 22</code></strong> عبور می‌کنند.
</blockquote>

---

## ۳. معماری Master Connection و Control Socket

<div class="cols-img">
  <div class="diagram-box">
    <img src="assets/mux_architecture.png" alt="SSH Multiplexing Architecture">
  </div>
  <div>
    <h3>سه جزء اصلی در OpenSSH</h3>
    <ol>
      <li><strong>Master Connection:</strong> اولین اتصال <code>ssh</code> که KEX و احراز هویت را انجام می‌دهد.</li>
      <li><strong>Control Socket:</strong> فایل <code>AF_UNIX</code> محلی (<code>dir 700</code> / <code>socket 600</code>) برای هماهنگی.</li>
      <li><strong>Channels (<code>PROTOCOL.mux</code>):</strong> کلاینت جدید با <code>MUX_C_NEW_SESSION</code> و ارسال FDها با <code>SCM_RIGHTS</code> کانال تازه می‌گیرد.</li>
    </ol>

```sshconfig
Host gpu-server
    ControlMaster auto
    ControlPath ~/.ssh/cm-%C
    ControlPersist 10m
```

  </div>
</div>

---

## ۴. چرخهٔ حیات Master Connection (`ControlPersist`)

<div class="cols-img">
  <div class="diagram-box">
    <img src="assets/control_persist_state.png" alt="ControlPersist State Diagram">
  </div>
  <div>
    <div class="card mb-sm">
      <h3>مراحل اصلی اتصال مادر</h3>
      <ul>
        <li><strong>Inactive → Establishing:</strong> شروع اولین دستور <code>ssh</code></li>
        <li><strong>Active:</strong> پذیرش نشست‌های جدید روی همان TCP</li>
        <li><strong>Persisting:</strong> پس از بستن آخرین ترمینال، تا پایان زمان <code>ControlPersist</code> در پس‌زمینه زنده می‌ماند</li>
      </ul>
    </div>
    <div class="card-blue">
      <h3>بازگشت به <code>Inactive</code></h3>
      <p class="no-mb">یا با اتمام timeout، یا با خطای شبکه/بستن دستی (<code>ssh -O exit</code>).</p>
    </div>
  </div>
</div>

---

## ۵. توالی ارتباط در SSH Multiplexing

<div class="seq-box">
  <img src="assets/mux_sequence.png" alt="SSH Multiplexing Sequence Diagram">
</div>

---

## ۶. حالت‌های Port Forwarding (`-L`، `-R`، `-D`)

| حالت | پرچم | محل شنود | اتصال به مقصد | سناریوی دنیای واقعی |
| --- | --- | --- | --- | --- |
| **Local** | `-L lport:host:rport` | Client | Server | دسترسی از لپ‌تاپ به داشبورد یا دیتابیس داخلی سرور |
| **Remote** | `-R rport:host:lport` | Server | Client | نمایش وب‌اپ لوکال برای همکار یا تست Webhook پشت NAT |
| **Dynamic** | `-D lport` | Client (SOCKS5) | Server (پویا) | عبور ترافیک مرورگر از یک سرور واسط برای چند مقصد |

<blockquote>
  <strong>نکتهٔ کلیدی در <code>-L 8888:127.0.0.1:8888</code>:</strong> آدرس <code>127.0.0.1:8888</code> در میانهٔ دستور از دید <strong>سرور (<code>gpu-server</code>)</strong> تفسیر می‌شود، نه کلاینت!
</blockquote>

---

## ۷. مسیر بسته: چرا روی `eth0` هیچ HTTP خام نیست؟

<div class="zone-labels">
  <span class="zone-pill zone-lo">کلاینت (loopback: lo)</span>
  <span class="zone-pill zone-eth">لینک شبکه (eth0 — محل tcpdump)</span>
  <span class="zone-pill zone-lo">سرور (loopback: lo)</span>
</div>

<div class="flow mt-xs">
  <div class="node">
    <div class="node-title">curl</div>
    <div class="node-sub">127.0.0.1:8888</div>
  </div>
  <div class="arrow-box">
    <div class="arrow-label">HTTP خام (lo)</div>
    <div class="arrow-line">──▶</div>
  </div>
  <div class="node node-primary">
    <div class="node-title">کلاینت SSH</div>
    <div class="node-sub-fa">رمزنگاری کانال</div>
  </div>
  <div class="arrow-box">
    <div class="arrow-label arrow-label-secure">TCP 22 رمز‌شده</div>
    <div class="arrow-line arrow-line-secure">════▶</div>
  </div>
  <div class="node node-secure">
    <div class="node-title">سرور sshd</div>
    <div class="node-sub-fa">رمزگشایی کانال</div>
  </div>
  <div class="arrow-box">
    <div class="arrow-label">HTTP خام (lo)</div>
    <div class="arrow-line">──▶</div>
  </div>
  <div class="node">
    <div class="node-title">وب‌سرور داخلی</div>
    <div class="node-sub">127.0.0.1:8888</div>
  </div>
</div>

<ul>
  <li><strong>روی <code>lo</code> کلاینت و سرور:</strong> HTTP خام وجود دارد، اما از کارت شبکهٔ خارجی عبور نمی‌کند.</li>
  <li><strong>روی <code>eth0</code>:</strong> <code>tcpdump</code> فقط بسته‌های رمز‌شدهٔ <strong><code>TCP 22</code></strong> (کانال <code>direct-tcpip</code>) را می‌بیند.</li>
</ul>

---

## ۸. دستور اصلی اسکریپت آزمایشگاه

در فایل <code>lab/scripts/capture_part3_tunneling.sh</code>:

```bash
sshpass -p labpass ssh -f -N -L 8888:127.0.0.1:8888 \
    -o StrictHostKeyChecking=accept-new \
    -o ExitOnForwardFailure=yes \
    -M -S "$control_socket" -v -E "$mux_log" labuser@gpu-server
```

| پرچم | کاربرد |
| --- | --- |
| `-f` / `-N` | انتقال به پس‌زمینه / بدون اجرای شل تعاملی (فقط نگهداری تونل) |
| `-L 8888:127.0.0.1:8888` | فوروارد پورت `8888` کلاینت به `127.0.0.1:8888` سرور |
| `-o ExitOnForwardFailure=yes` | خروج با خطا در صورت شکست فوروارد (جلوگیری از تست کاذب) |
| `-M -S "$control_socket"` | فعال‌سازی Master و تعیین مسیر دقیق Unix Control Socket |

---

<!-- _class: demo-title -->
<!-- _backgroundColor: #0f766e -->
<!-- _paginate: false -->

<span class="badge">بخش عملی — اجرای زنده</span>

# دموی زنده در ترمینال

۱. رد اتصال مستقیم به <code>gpu-server:8888</code><br>
۲. دریافت داشبورد داخلی از طریق تونل <code>-L</code><br>
۳. اثبات Multiplexing با <code>ss</code> و <code>04_mux_verbose.log</code>

---

<!-- _class: demo-title -->
<!-- _backgroundColor: #1e3a8a -->
<!-- _paginate: false -->

<span class="badge">تحلیل شبکه — فایل <code>04_port_forwarding.pcapng</code></span>

# بررسی خروجی Wireshark

فیلترهای کلیدی: &nbsp;<code>tcp.port == 22 && ssh</code> &nbsp;|&nbsp; <code>tcp.port == 8888</code> &nbsp;|&nbsp; <code>http</code>

<p class="demo-note">
  نکتهٔ Wireshark 4.0: برای بسته‌های رمز‌شده با <code>chacha20-poly1305@openssh.com</code> از فیلتر <code>ssh && !ssh.protocol && !ssh.message_code</code> استفاده کنید.
</p>

---

## ۹. ملاحظات امنیتی و جمع‌بندی نهایی

<div class="cols">
  <div class="card">
    <h3>محدودیت‌ها و نکات امنیتی</h3>
    <ul>
      <li><strong>امنیت <code>ControlPath</code>:</strong> مجوز <code>700/600</code> الزامی است؛ دسترسی به سوکت یعنی اجرای دستور بدون رمز.</li>
      <li><strong>TCP Head-of-Line Blocking:</strong> گم‌شدن بسته در لایهٔ ۴ (TCP) همهٔ کانال‌ها را لحظه‌ای متوقف می‌کند.</li>
      <li><strong>SPOF و <code>MaxSessions</code>:</strong> مرگ master همه را قطع می‌کند؛ سقف پیش‌فرض سرور <code>10</code> کانال است.</li>
    </ul>
  </div>
  <div class="card-blue">
    <h3>جمع‌بندی ۳ بخش پروژه</h3>
    <ol>
      <li><strong>بخش ۱ (محرمانگی):</strong> <code>Curve25519</code> + <code>ChaCha20-Poly1305</code> با PFS.</li>
      <li><strong>بخش ۲ (اعتماد و هویت):</strong> <code>Ed25519</code> + <code>known_hosts</code> + <code>PK_OK</code>.</li>
      <li><strong>بخش ۳ (تونلینگ):</strong> Multiplexing و <code>-L</code> روی یک <code>TCP 22</code> بدون نشت HTTP یا پورت <code>8888</code> روی <code>eth0</code>.</li>
    </ol>
  </div>
</div>

---

<!-- _class: lead -->
<!-- _backgroundColor: #0f172a -->
<!-- _paginate: false -->

# پایان ارائه

<div class="divider"></div>

<p>سپاس از توجه شما</p>
