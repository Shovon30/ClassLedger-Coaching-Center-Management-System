"use strict";
// This file shares the existing API, element and form helpers in app.js.
function glyph(name) {
  const icon = element("i", undefined, "icon i-" + name);
  icon.setAttribute("aria-hidden", "true");
  return icon;
}

const narrow = matchMedia("(max-width: 960px)");
const day = { sessions: [] };
function closePopovers(except) {
  for (const panel of document.querySelectorAll(".flyout:not([hidden])")) {
    if (panel === except) continue;
    panel.hidden = true;
    if (panel.id !== "matches")
      document
        .querySelector('[aria-controls="' + panel.id + '"]')
        .setAttribute("aria-expanded", "false");
  }
}
function popover(trigger, open) {
  const panel = $(trigger.getAttribute("aria-controls"));
  closePopovers();
  panel.hidden = !open;
  if (trigger.tagName === "BUTTON")
    trigger.setAttribute("aria-expanded", String(open));
}
function drawer(open) {
  const mobile = narrow.matches;
  const shell = document.querySelector(".shell");
  shell.classList.toggle("drawer", mobile && open);
  $("sidebar").inert = mobile && !open;
  $("body-area").inert = mobile && open;
  const expanded = mobile ? open : !shell.classList.contains("compact");
  $("toggle-nav").setAttribute("aria-expanded", String(expanded));
  $("toggle-nav").title = expanded
    ? "Collapse navigation"
    : "Expand navigation";
  if (mobile && open) $("dismiss-nav").focus();
}

function setupChrome() {
  const root = document.documentElement;
  let themeTimer, transition;
  function labelTheme() {
    const dark = root.dataset.theme === "dark";
    const action = "Switch to " + (dark ? "light" : "dark") + " mode";
    $("theme").setAttribute("aria-label", action);
    $("theme").title = $("profile-theme").textContent = action;
    document.querySelector('meta[name="theme-color"]').content = dark
      ? "#0B1120"
      : "#F8FAFC";
  }
  labelTheme();
  $("theme").onclick = $("profile-theme").onclick = () => {
    const change = () => {
      root.dataset.theme = root.dataset.theme === "dark" ? "light" : "dark";
      try {
        localStorage.setItem("classledger.theme", root.dataset.theme);
      } catch {}
      labelTheme();
    };
    if (reducedMotion.matches) return change();
    // Animate a wipe between two high-contrast snapshots instead of fading text through gray.
    if (document.startViewTransition) {
      transition?.skipTransition();
      const rect = $("theme").getBoundingClientRect();
      root.style.setProperty(
        "--origin",
        rect.left +
          rect.width / 2 +
          "px " +
          (rect.top + rect.height / 2) +
          "px",
      );
      transition = document.startViewTransition(change);
    } else {
      root.classList.add("switching");
      change();
      clearTimeout(themeTimer);
      themeTimer = setTimeout(() => root.classList.remove("switching"), 400);
    }
  };
  drawer(false);
  narrow.addEventListener("change", () => drawer(false));
  $("toggle-nav").onclick = () => {
    if (!narrow.matches)
      document.querySelector(".shell").classList.toggle("compact");
    drawer(true);
  };
  $("dismiss-nav").onclick = $("scrim").onclick = () => {
    drawer(false);
    $("toggle-nav").focus();
  };
  for (const id of ["notifications", "account"]) {
    const trigger = $(id);
    trigger.onclick = () =>
      popover(trigger, trigger.getAttribute("aria-expanded") !== "true");
  }
  const field = $("global");
  field.disabled = true;
  const hint = field.placeholder;
  new ResizeObserver(() => {
    field.placeholder = field.clientWidth < 251 ? "Search…" : hint;
  }).observe(field);
  if (/Mac/.test(navigator.platform)) $("shortcut").textContent = "⌘ K";
  field.oninput = field.onfocus = findRecords;
  field.onkeydown = (e) => {
    if (!$("matches").hidden && ["Enter", "ArrowDown"].includes(e.key)) {
      const first = $("matches").querySelector("button");
      if (first) {
        e.preventDefault();
        e.key === "Enter" ? first.click() : first.focus();
      }
    }
  };
  $("matches").onkeydown = (e) => {
    if (e.key === "ArrowUp" || e.key === "ArrowDown") {
      e.preventDefault();
      const target =
        e.key === "ArrowUp"
          ? e.target.previousElementSibling || field
          : e.target.nextElementSibling;
      target?.focus();
    }
  };
  document.addEventListener("click", (e) => {
    if (!e.target.closest(".search-wrap, .pop")) closePopovers();
  });
  document.addEventListener("focusin", (e) => {
    const panel = e.target
      .closest(".search-wrap, .pop")
      ?.querySelector(".flyout");
    closePopovers(panel);
  });
  document.addEventListener("keydown", (e) => {
    if ($("dialog").open) return;
    if (e.key === "Escape") {
      if (document.querySelector(".drawer")) $("dismiss-nav").click();
      const open = document.querySelector(".flyout:not([hidden])");
      if (open)
        document.querySelector('[aria-controls="' + open.id + '"]').focus();
      closePopovers();
    }
    if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === "k") {
      e.preventDefault();
      drawer(false);
      field.focus();
      field.select();
    }
  });
}

function findRecords() {
  const field = $("global"),
    box = $("matches"),
    text = field.value.trim().toLowerCase();
  box.replaceChildren();
  if (text) {
    for (const [key, pageName, fieldName] of [
      ["students", "People", "student_name"],
      ["batches", "Teaching", "batch_name"],
      ["exams", "Exams", "exam_name"],
      ["teachers", "People", "teacher_name"],
      ["subjects", "Teaching", "subject_name"],
      ["guardians", "People", "guardian_name"],
    ]) {
      for (const row of data[key]) {
        const name = row[fieldName];
        if (!name.toLowerCase().includes(text)) continue;
        const item = button(name, () => go(pageName, key, name), "result");
        item.prepend(glyph(icons[pageName]));
        item.append(element("small", displayName(key)));
        box.append(item);
      }
    }
    if (!box.childElementCount) box.append(element("p", "No matching names."));
  }
  popover(field, !!text);
}

function updateNotices() {
  const inbox = $("inbox");
  inbox.replaceChildren(element("h2", "Notifications"));
  const unmarked =
    day.available && day.records.filter((r) => !r.attendance_status).length;
  const open = data.invoices.filter((r) => Number(r.balance) > 0).length;
  const pending = data["reports/results"].filter(
    (r) => r.marks_obtained == null,
  ).length;
  function add(icon, title, fn) {
    const control = button(
      title,
      () => {
        closePopovers();
        fn();
      },
      "result",
    );
    control.prepend(glyph(icon));
    inbox.append(control);
  }
  if (unmarked)
    add(
      "clipboard-check",
      count(
        unmarked,
        "unmarked attendance entry",
        "unmarked attendance entries",
      ) + " today",
      markAttendance,
    );
  if (open)
    add("wallet", count(open, "invoice", "invoices") + " with a balance", () =>
      go("Fees", "reports/outstanding-fees"),
    );
  if (pending)
    add(
      "graduation-cap",
      count(pending, "pending exam score", "pending exam scores"),
      () => go("Exams", "reports/results"),
    );
  $("notifications").classList.toggle("has-news", inbox.childElementCount > 1);
  if (inbox.childElementCount === 1)
    inbox.append(element("p", "No pending items."));
}

function count(n, singular, plural) {
  return n + " " + (n === 1 ? singular : plural);
}
function clock(time) {
  const [h, m] = time.split(":");
  return (Number(h) % 12 || 12) + ":" + m + (Number(h) < 12 ? " AM" : " PM");
}
function interval(session) {
  return clock(session.start_time) + " – " + clock(session.end_time);
}
function monthLabel(date, format = "long") {
  return new Date(date + "T12:00:00").toLocaleDateString("en-US", {
    month: format,
    year: "numeric",
  });
}
function total(rows, field) {
  // Aggregate whole poisha. SQL Server remains the authority for balances.
  return (
    rows.reduce((sum, row) => sum + Math.round(Number(row[field]) * 100), 0) /
    100
  );
}
async function loadDay() {
  // The demo replays the last day of classes in the fixture. Its financial data spans full months.
  day.date = offline
    ? "2026-09-21"
    : new Intl.DateTimeFormat("sv-SE", { timeZone: "Asia/Dhaka" }).format(
        new Date(),
      );
  day.month = day.date.slice(0, 7);
  day.sessions = data.sessions
    .filter((s) => s.session_date === day.date)
    .sort((a, b) => a.start_time.localeCompare(b.start_time));
  day.available = false;
  day.records = [];
  try {
    const rosters = await Promise.all(
      day.sessions.map((s) => api("sessions/" + s.session_id + "/attendance")),
    );
    day.records = rosters.flatMap((r) => r.records);
    day.available = true;
  } catch {
    // A failed register must never appear as 0% attendance.
    note(
      "Today’s attendance could not be loaded. Open Attendance to check the registers.",
      true,
    );
  }
  $("context").textContent = offline
    ? "Read-only demo using sample records. Syllabus percentages are examples."
    : "Local workspace · ClassLedgerDB · Dhaka time. Syllabus progress is saved only in this browser.";
}

function markAttendance() {
  if (!day.sessions.length) return go("Attendance", "sessions");
  if (day.sessions.length === 1)
    return openRegister("sessions", day.sessions[0]);
  const { form } = startDialog("Choose today’s class");
  for (const session of day.sessions) {
    const entry = button(
      session.batch_name,
      () => openRegister("sessions", session),
      "result",
    );
    entry.prepend(glyph("calendar-clock"));
    entry.append(element("small", interval(session)), glyph("chevron-right"));
    form.append(entry);
  }
}

function metrics(active, scheduled) {
  const payments = data.payments.filter((p) =>
    p.payment_date.startsWith(day.month),
  );
  const present = day.records.filter((r) =>
    ["Present", "Late"].includes(r.attendance_status),
  ).length;
  const marked = day.records.filter((r) =>
    ["Present", "Late", "Absent"].includes(r.attendance_status),
  ).length;
  const missing = day.records.filter((r) => !r.attendance_status).length;
  const rate = marked ? Math.round((100 * present) / marked) + "%" : "—";
  const attendance = !day.available
    ? "Unavailable"
    : !day.sessions.length
      ? "No classes today"
      : (marked
          ? present + " of " + marked + " attended"
          : "No counted marks") +
        (missing ? " · " + missing + " unmarked" : "");
  const enrolled = data.students.filter(
    (s) => s.student_status === "Active",
  ).length;
  const items = [
    [
      "Total Students",
      "users",
      "teal",
      data.students.length,
      count(enrolled, "active student", "active students"),
      () => go("People"),
    ],
    [
      "Active Batches",
      "layers",
      "blue",
      active.length,
      scheduled + " scheduled today",
      () => go("Teaching"),
    ],
    [
      "Today’s Attendance",
      "clipboard-check",
      "violet",
      rate,
      attendance,
      () => go("Attendance"),
    ],
    [
      "Monthly Fee Collection",
      "wallet",
      "amber",
      money(total(payments, "amount_paid")),
      monthLabel(day.date) +
        " · " +
        count(payments.length, "payment", "payments"),
      () => go("Fees", "payments", day.month),
    ],
  ];
  for (const [title, icon, color, value, detail, action] of items) {
    const card = button("", action, "metric");
    const badge = element("span", undefined, "badge " + color);
    badge.append(glyph(icon));
    card.append(
      badge,
      element("span", title, "metric-title"),
      element("strong", value),
      element("small", detail),
    );
    if (icon === "clipboard-check")
      card.title =
        "Present and late marks divided by present, late and absent marks. Excused and unmarked entries are excluded.";
    $("metrics").append(card);
  }
}

function bar(value, cls = "paid") {
  const track = element("span", undefined, "track " + cls),
    fill = element("span");
  fill.style.width = Math.max(0, Math.min(100, value)) + "%";
  track.append(fill);
  return track;
}

// The 12-table model has no syllabus field. Never infer progress from attendance.
function syllabus(batch) {
  const key = "classledger.syllabus." + batch.batch_id;
  const examples = { 1: 75, 2: 0, 3: 50 };
  let value = offline ? examples[batch.batch_id] : null;
  if (!offline) {
    try {
      const stored = localStorage.getItem(key);
      if (stored !== null && /^(100|[1-9]?\d)$/.test(stored))
        value = Number(stored);
    } catch {}
  }
  const progress = offline
    ? element("span", undefined, "progress")
    : button("", edit, "progress");
  progress.title = offline
    ? "Example syllabus progress"
    : "Edit syllabus progress on this device";
  if (!offline)
    progress.setAttribute(
      "aria-label",
      "Set syllabus progress for " +
        batch.batch_name +
        (value == null ? "" : ", currently " + value + "%"),
    );
  if (value == null) progress.append(glyph("pencil"), "Set progress");
  else
    progress.append(
      bar(value, value >= 70 ? "paid" : "upcoming"),
      element("span", value + "%"),
    );
  function edit() {
    const { form, error } = startDialog(batch.batch_name + " · syllabus");
    const label = element("label", "Syllabus completed (%)");
    const input = element("input");
    Object.assign(input, {
      type: "number",
      min: "0",
      max: "100",
      step: "1",
      required: true,
      value: value ?? "",
    });
    label.append(input);
    const save = element("button", "Save progress", "primary");
    form.append(
      label,
      element("p", "Saved only in this browser on this device."),
      error,
      save,
    );
    form.onsubmit = (e) => {
      e.preventDefault();
      try {
        localStorage.setItem(key, String(input.valueAsNumber));
      } catch {
        error.textContent = "Allow browser storage to save progress.";
        return;
      }
      $("dialog").close();
      progress.replaceWith(syllabus(batch));
    };
    input.focus();
  }
  return progress;
}

function activeRows(active) {
  const enrollments = new Map(
    data.enrollments.map((r) => [r.enrollment_id, r.batch_id]),
  );
  const invoices = data.invoices.filter((r) =>
    r.billing_month.startsWith(day.month),
  );
  if (offline) {
    const column = $("fee-period").previousElementSibling;
    column.textContent = "Syllabus Progress";
    column.append(element("span", "Sample", "sample"));
  }
  $("fee-period").title = "Issued invoices for " + monthLabel(day.date);
  $("no-batches").hidden = active.length > 0;
  for (const batch of active) {
    const sessions = day.sessions.filter((s) => s.batch_id === batch.batch_id);
    const bills = invoices.filter(
      (r) => enrollments.get(r.enrollment_id) === batch.batch_id,
    );
    const row = $("active-rows").insertRow();
    const name = element("div", undefined, "subject");
    const badge = element(
      "span",
      undefined,
      "badge " + ["blue", "amber", "violet", "teal"][(batch.batch_id - 1) % 4],
    );
    const subject = batch.subject_name.toLowerCase();
    badge.append(
      glyph(
        subject.includes("physics")
          ? "atom"
          : subject.includes("math")
            ? "calculator"
            : "book-open",
      ),
    );
    const info = element("div");
    info.append(
      element("strong", batch.batch_name),
      element("small", batch.teacher_name),
    );
    name.append(badge, info);
    row.insertCell().append(name);
    const timing = row.insertCell();
    timing.dataset.label = "Today";
    if (!sessions.length)
      timing.append(element("span", "No class today", "muted"));
    for (const session of sessions) {
      const time = button(
        interval(session),
        () => openRegister("sessions", session),
        "time",
      );
      time.prepend(glyph("clock-3"));
      timing.append(time);
    }
    const seats = row.insertCell();
    seats.dataset.label = "Students";
    seats.append(
      batch.active_enrollments,
      element("span", " / " + batch.capacity, "muted"),
    );
    const progress = row.insertCell();
    progress.dataset.label = offline ? "Syllabus · sample" : "Syllabus";
    progress.append(syllabus(batch));
    const fee = row.insertCell();
    fee.dataset.label = "Fee status";
    const balance = total(bills, "balance");
    const badgeFee = status(
      !bills.length ? "No invoice" : balance > 0 ? "Pending" : "Paid",
    );
    badgeFee.title =
      monthLabel(day.date) +
      " · " +
      count(bills.length, "invoice", "invoices") +
      " · " +
      money(balance) +
      " outstanding";
    fee.append(badgeFee);
    const open = button(
      "",
      () => go("Teaching", "batches", batch.batch_name),
      "icon-btn",
    );
    open.setAttribute("aria-label", "View " + batch.batch_name);
    open.append(glyph("chevron-right"));
    row.insertCell().append(open);
  }
}
function summaries() {
  const summary = panel("Fee Overview"),
    schedule = panel("Today’s Classes");
  const months = [...new Set(data.invoices.map((r) => r.billing_month))]
    .sort()
    .slice(-3);
  summary.firstChild.append(button("View fees", () => go("Fees"), "textbtn"));
  const amounts = element("div", undefined, "amounts");
  for (const [label, field] of [
    ["Billed", "amount_due"],
    ["Received", "total_paid"],
    ["Outstanding", "balance"],
  ]) {
    const item = element("div");
    item.append(
      element("small", label),
      element("strong", money(total(data.invoices, field))),
    );
    amounts.append(item);
  }
  summary.append(amounts);
  for (const month of months) {
    const list = data.invoices.filter((r) => r.billing_month === month);
    const due = total(list, "amount_due"),
      paid = total(list, "total_paid");
    const label = element("div", undefined, "pair");
    label.append(
      element("span", monthLabel(month, "short")),
      element("span", money(paid) + " / " + money(due)),
    );
    summary.append(label, bar(due ? (paid * 100) / due : 0));
  }
  summary.append(
    element("small", "All-time totals and payments by invoice month."),
  );
  schedule.firstChild.append(
    button("All sessions", () => go("Teaching", "sessions"), "textbtn"),
  );
  if (!day.sessions.length)
    schedule.append(element("p", "No sessions scheduled today.", "empty"));
  for (const session of day.sessions) {
    const item = button(
      "",
      () => openRegister("sessions", session),
      "class-row",
    );
    const label = element("span");
    label.append(
      element("strong", session.batch_name),
      element("small", session.topic || "Class session"),
    );
    item.append(
      label,
      element("span", interval(session)),
      glyph("chevron-right"),
    );
    schedule.append(item);
  }
  $("details").append(schedule, summary);
  const people = panel("Student Register");
  people.firstChild.append(
    button("View students", () => go("People"), "textbtn"),
  );
  people.append(dataTable(columns.students, data.students.slice(0, 5)));
  $("workspace").append(people);
}

function overview() {
  $("workspace").append($("dashboard").content.cloneNode(true));
  const active = data.batches.filter((b) => b.batch_status === "Active");
  const starts = new Map();
  day.sessions.forEach((s) => {
    if (!starts.has(s.batch_id)) starts.set(s.batch_id, s.start_time);
  });
  active.sort((a, b) =>
    (starts.get(a.batch_id) || "Z").localeCompare(
      starts.get(b.batch_id) || "Z",
    ),
  );
  const scheduled = active.filter((b) => starts.has(b.batch_id)).length;
  $("today").dateTime = day.date;
  $("today").textContent = new Date(day.date + "T12:00:00").toLocaleDateString(
    "en-US",
    { weekday: "long", year: "numeric", month: "long", day: "numeric" },
  );
  if (offline) $("today").after(element("span", "Demo", "demo"));
  $("schedule-count").textContent = scheduled
    ? "You have " +
      count(scheduled, "batch", "batches") +
      " scheduled for today."
    : "No batches are scheduled for today.";
  $("add-student").onclick = () => openForm("students");
  $("mark").onclick = markAttendance;
  $("view-batches").onclick = () => go("Teaching");
  metrics(active, scheduled);
  activeRows(active);
  summaries();
}
