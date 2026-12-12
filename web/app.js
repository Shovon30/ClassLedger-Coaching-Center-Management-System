"use strict";
const $ = (id) => document.getElementById(id);
const money = (n) =>
  "৳" +
  Number(n).toLocaleString("en-IN", {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
  });
const human = (key) =>
  key.replaceAll("_", " ").replace(/^./, (c) => c.toUpperCase());
const offline = window.CLASSLEDGER_SNAPSHOT;
const data = {};
const pages = {
  Overview: [
    "Dashboard",
    "Students, teaching and collections across the center.",
    [],
  ],
  People: [
    "Students",
    "Student profiles and the people who support them.",
    ["students", "guardians", "teachers"],
  ],
  Teaching: [
    "Batches & Schedules",
    "Class schedules, enrollments and subjects.",
    ["batches", "sessions", "enrollments", "subjects"],
  ],
  Attendance: [
    "Attendance",
    "Open a class register to record eligible students.",
    ["sessions", "reports/attendance"],
  ],
  Fees: [
    "Fee Management",
    "Monthly charges, installments and outstanding balances.",
    ["invoices", "payments", "reports/outstanding-fees"],
  ],
  Exams: [
    "Exams & Results",
    "Create assessments and record scores by enrollment.",
    ["exams", "reports/results"],
  ],
  Reports: [
    "Reports",
    "Database views for attendance, fees and performance.",
    [
      "reports/attendance",
      "reports/outstanding-fees",
      "reports/payments",
      "reports/results",
    ],
  ],
};
const icons = {
  Overview: "layout-dashboard",
  Teaching: "calendar-days",
  People: "users",
  Attendance: "clipboard-check",
  Fees: "wallet",
  Exams: "graduation-cap",
  Reports: "chart-no-axes-combined",
};
const labels = {
  "reports/attendance": "Attendance summary",
  "reports/outstanding-fees": "Outstanding fees",
  "reports/payments": "Payment history",
  "reports/results": "Exam results",
};
const displayName = (k) => labels[k] || human(k);
const columns = {
  students: [
    "student_name",
    "guardian_name",
    "admission_date",
    "student_status",
  ],
  guardians: ["guardian_name", "phone", "email", "address"],
  teachers: ["teacher_name", "phone", "joining_date", "teacher_status"],
  subjects: ["subject_name", "description"],
  batches: [
    "batch_name",
    "subject_name",
    "teacher_name",
    "active_enrollments",
    "capacity",
    "monthly_fee",
    "batch_status",
  ],
  enrollments: [
    "student_name",
    "batch_name",
    "enrollment_date",
    "agreed_monthly_fee",
    "enrollment_status",
  ],
  sessions: ["batch_name", "session_date", "start_time", "end_time", "topic"],
  exams: ["exam_name", "batch_name", "exam_date", "total_marks"],
  invoices: [
    "student_name",
    "batch_name",
    "billing_month",
    "amount_due",
    "total_paid",
    "balance",
    "payment_status",
  ],
  payments: [
    "student_name",
    "batch_name",
    "payment_date",
    "amount_paid",
    "payment_method",
    "transaction_reference",
  ],
  "reports/attendance": [
    "student_name",
    "batch_name",
    "eligible_sessions",
    "present_count",
    "late_count",
    "absent_count",
    "excused_count",
    "missing_marks",
    "attendance_percent",
    "is_provisional",
  ],
  "reports/results": [
    "student_name",
    "exam_name",
    "batch_name",
    "exam_date",
    "marks_obtained",
    "total_marks",
    "score_percent",
    "result_status",
  ],
  "reports/outstanding-fees": [
    "student_name",
    "batch_name",
    "billing_month",
    "due_date",
    "balance",
    "is_overdue",
  ],
};
columns["reports/payments"] = columns.payments;
const specs = {
  guardians: ["guardian_name", "phone", "email?", "address?"],
  students: [
    "student_name",
    "guardian_id",
    "admission_date",
    "date_of_birth?",
    "phone?",
    "student_status",
  ],
  teachers: [
    "teacher_name",
    "phone",
    "joining_date",
    "email?",
    "teacher_status",
  ],
  subjects: ["subject_name", "description?"],
  batches: [
    "batch_name",
    "subject_id",
    "teacher_id",
    "academic_level",
    "monthly_fee",
    "capacity",
    "batch_status",
  ],
  enrollments: [
    "student_id",
    "batch_id",
    "enrollment_date",
    "agreed_monthly_fee?",
  ],
  sessions: ["batch_id", "session_date", "start_time", "end_time", "topic?"],
  invoices: ["enrollment_id", "billing_month", "due_date"],
  payments: [
    "invoice_id",
    "amount_paid",
    "payment_date",
    "payment_method",
    "transaction_reference?",
  ],
  exams: ["batch_id", "exam_name", "exam_date", "total_marks"],
};
const names = {
  students: "student",
  guardians: "guardian",
  teachers: "teacher",
  subjects: "subject",
  batches: "batch",
  enrollments: "enrollment",
  sessions: "session",
  invoices: "invoice",
  payments: "payment",
  exams: "exam",
};
const options = {
  student_status: ["Active", "Inactive", "Graduated"],
  teacher_status: ["Active", "Inactive"],
  batch_status: ["Active", "Inactive", "Completed"],
  payment_method: ["Cash", "Bank Transfer", "Mobile Banking"],
};
const refs = {
  student_id: "students",
  guardian_id: "guardians",
  teacher_id: "teachers",
  subject_id: "subjects",
  batch_id: "batches",
  enrollment_id: "enrollments",
  invoice_id: "invoices",
};
let page = "Overview",
  tab = "",
  search = "";
function element(tag, text, cls) {
  const e = document.createElement(tag);
  if (text !== undefined) e.textContent = text;
  if (cls) e.className = cls;
  return e;
}
function button(label, fn, cls = "secondary") {
  const b = element("button", label, cls);
  b.type = "button";
  b.onclick = fn;
  return b;
}
function status(text) {
  const b = element("span", text, "pill");
  if (["Partially paid", "Pending", "Unpaid"].includes(text))
    b.classList.add("warn");
  if (["No invoice", "Withdrawn", "Inactive", "Graduated"].includes(text))
    b.classList.add("off");
  return b;
}
function note(text, error = false) {
  $("message").replaceChildren();
  if (text)
    $("message").append(element("div", text, error ? "notice err" : "notice"));
}
async function api(resource, method = "GET", body) {
  if (offline) {
    if (method !== "GET")
      throw Error("Open the local application to save changes.");
    if (!(resource in offline))
      throw Error("Register unavailable in this snapshot.");
    return offline[resource];
  }
  const response = await fetch("/api/" + resource, {
    method,
    headers: body ? { "Content-Type": "application/json" } : {},
    body: body ? JSON.stringify(body) : undefined,
  });
  const result = await response
    .json()
    .catch(() => ({ message: "The server did not return JSON." }));
  if (!response.ok)
    throw Error(result.message || "Could not complete request.");
  return result;
}
async function refresh() {
  const keys = Object.keys(columns);
  await Promise.all(
    keys.map(async (key) => {
      const result = await api(key);
      data[key] = result[key.split("/").pop().replaceAll("-", "_")];
    }),
  );
  await loadDay();
  updateNotices();
}
const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)");

function placeLens(group) {
  const key = group.querySelector(
    '[aria-current="page"], [aria-pressed="true"]',
  );
  if (!key || group.hidden) return;
  const lens = group.firstElementChild;
  lens.style.transform = `translate3d(${key.offsetLeft}px, ${key.offsetTop}px, 0)`;
  lens.style.width = key.offsetWidth + "px";
  lens.style.height = key.offsetHeight + "px";
}

const keyLayout = new ResizeObserver((entries) => {
  for (const entry of entries) placeLens(entry.target);
});

function updateKeys(group, keys, selection) {
  group.hidden = keys.length === 0;
  if (group.hidden) return;
  const mainNav = group.id === "nav";
  const signature = keys.join("|");
  if (group.dataset.keys !== signature) {
    const lens = element("span", undefined, "key-lens");
    lens.setAttribute("aria-hidden", "true");
    lens.append(element("span", undefined, "key-surface"));
    group.replaceChildren(lens);
    keys.forEach((key) => {
      const control = button(
        mainNav ? "" : displayName(key),
        () => (mainNav ? go(key) : go(page, key)),
        "key",
      );
      control.dataset.key = key;
      if (mainNav) {
        const title = pages[key][0];
        control.append(glyph(icons[key]), element("span", title, "nav-label"));
        control.setAttribute("aria-label", title);
        control.title = title;
      }
      group.append(control);
    });
    group.dataset.keys = signature;
    keyLayout.observe(group);
  }
  const previous = group.querySelector(
    '[aria-current="page"], [aria-pressed="true"]',
  );
  for (const control of group.querySelectorAll("button")) {
    const active = control.dataset.key === selection;
    if (mainNav) {
      if (active) control.setAttribute("aria-current", "page");
      else control.removeAttribute("aria-current");
    } else {
      control.setAttribute("aria-pressed", String(active));
    }
  }
  placeLens(group);
  if (
    previous &&
    previous.dataset.key !== selection &&
    !reducedMotion.matches
  ) {
    const surface = group.querySelector(".key-surface");
    const vertical = mainNav && getComputedStyle(group).display === "grid";
    for (const animation of surface.getAnimations()) animation.cancel();
    surface.animate(
      [
        { transform: "scale(1)", opacity: 1 },
        {
          opacity: vertical ? 0.12 : 1,
          transform: vertical ? "scale(.99,1.12)" : "scale(1.055,.94)",
          offset: 0.32,
        },
        { transform: "scale(1)", opacity: 1 },
      ],
      { duration: 380, easing: "ease-in-out" },
    );
  }
}

function go(next, section, filter = "") {
  closePopovers();
  const wasDrawerOpen =
    narrow.matches && $("sidebar").contains(document.activeElement);
  drawer(false);
  $("global").value = "";
  window.scrollTo(0, 0);
  const nextTab = section || pages[next][2][0] || "";
  const changed = page !== next || tab !== nextTab;
  page = next;
  tab = nextTab;
  search = filter;
  note("");
  render();
  if (wasDrawerOpen) $("content").focus({ preventScroll: true });
  if (changed && !reducedMotion.matches) {
    const workspace = $("workspace");
    for (const animation of workspace.getAnimations()) animation.cancel();
    workspace.animate(
      [
        { opacity: 0.74, transform: "translateY(4px)" },
        { opacity: 1, transform: "none" },
      ],
      { duration: 220, easing: "cubic-bezier(.2,.75,.25,1)" },
    );
  }
}
function dataTable(keys, records, action) {
  const scroll = element("div", undefined, "scroll");
  // Wide reports remain scrollable with arrow keys on small screens.
  scroll.tabIndex = 0;
  scroll.setAttribute("role", "region");
  scroll.setAttribute(
    "aria-label",
    (tab ? displayName(tab) : "Student register") + " table",
  );
  const t = element("table"),
    head = t.createTHead().insertRow();
  for (const k of keys) {
    const th = element("th", human(k));
    th.scope = "col";
    head.append(th);
  }
  if (action) head.append(element("th", "Action"));
  const tbody = t.createTBody();
  for (const r of records) {
    const tr = tbody.insertRow();
    for (const k of keys) {
      const td = tr.insertCell(),
        v = r[k];
      if (k.endsWith("_status") && v) td.append(status(v));
      else if (v === null || v === undefined)
        td.textContent = k.endsWith("_percent") ? "—" : "—";
      else if (k.endsWith("_percent")) td.textContent = v + "%";
      else if (typeof v === "boolean") td.textContent = v ? "Yes" : "No";
      else if (
        [
          "monthly_fee",
          "amount_due",
          "total_paid",
          "amount_paid",
          "balance",
          "agreed_monthly_fee",
        ].includes(k)
      )
        td.textContent = money(v);
      else td.textContent = v;
    }
    if (action) tr.insertCell().append(action(r));
  }
  scroll.append(t);
  if (!records.length)
    scroll.append(element("p", "No matching records.", "empty"));
  return scroll;
}
function panel(title) {
  const p = element("section", undefined, "panel"),
    h = element("div", undefined, "panelhead");
  h.append(element("h2", title));
  p.append(h);
  return p;
}
function showTable() {
  const host = $("table-host"),
    term = search.trim().toLowerCase(),
    keys = columns[tab];
  const rows = data[tab].filter((r) =>
    keys.some((k) =>
      String(r[k] ?? "")
        .toLowerCase()
        .includes(term),
    ),
  );
  let action;
  if (
    ["students", "guardians", "teachers", "subjects", "batches"].includes(tab)
  )
    action = (r) => button("Edit", () => openForm(tab, r), "textbtn");
  if (tab === "sessions" || tab === "exams")
    action = (r) =>
      button(
        tab === "sessions" ? "Register" : "Scores",
        () => openRegister(tab, r),
        "textbtn",
      );
  if (tab === "invoices")
    action = (r) =>
      Number(r.balance) > 0
        ? button(
            "Record payment",
            () => openForm("payments", null, { invoice_id: r.invoice_id }),
            "textbtn",
          )
        : element("span", "—");
  host.replaceChildren(dataTable(keys, rows, action));
}
function render() {
  document.title = "ClassLedger | " + pages[page][0];
  $("title").textContent = pages[page][0];
  $("subtitle").textContent = pages[page][1];
  $("page-heading").hidden = page === "Overview";
  updateKeys($("nav"), Object.keys(icons), page);
  updateKeys($("sections"), pages[page][2], tab);
  $("actions").replaceChildren();
  $("workspace").replaceChildren();
  if (page === "Overview") {
    overview();
    return;
  }
  if (specs[tab]) {
    $("actions").append(
      button(
        tab === "payments" ? "Record payment" : "Add " + names[tab],
        () => openForm(tab),
        "primary",
      ),
    );
    $("actions").firstChild.prepend(glyph("plus"));
  }
  const box = element("section", undefined, "panel"),
    tools = element("div", undefined, "tools"),
    input = element("input");
  input.type = "search";
  input.value = search;
  input.placeholder = "Search records";
  input.setAttribute("aria-label", "Search records");
  input.oninput = () => {
    search = input.value;
    showTable();
  };
  tools.append(element("h2", displayName(tab)), input);
  const host = element("div");
  host.id = "table-host";
  box.append(tools, host);
  $("workspace").append(box);
  showTable();
}
function refLabel(k, r) {
  if (k === "enrollment_id") return r.student_name + " · " + r.batch_name;
  if (k === "invoice_id")
    return (
      r.student_name +
      " · " +
      r.batch_name +
      " · " +
      r.billing_month +
      " · balance " +
      money(r.balance)
    );
  return r[k.replace(/_id$/, "_name")];
}
function control(key, optional, value) {
  let input;
  if (refs[key] || options[key]) {
    input = element("select");
    input.add(
      new Option("Select " + human(key.replace(/_id$/, "")).toLowerCase(), ""),
    );
    if (refs[key])
      for (const r of data[refs[key]]) {
        if (key === "invoice_id" && Number(r.balance) <= 0) continue;
        input.add(new Option(refLabel(key, r), r[key]));
      }
    else
      for (const choice of options[key]) input.add(new Option(choice, choice));
    input.value = value ?? (options[key] ? options[key][0] : "");
  } else {
    input = element("input");
    if (key.endsWith("_date") || key === "date_of_birth") input.type = "date";
    else if (key === "billing_month") input.type = "month";
    else if (key.endsWith("_time")) {
      input.type = "time";
      input.step = 1;
    } else if (
      [
        "capacity",
        "monthly_fee",
        "agreed_monthly_fee",
        "amount_paid",
        "total_marks",
      ].includes(key)
    ) {
      input.type = "number";
      input.step = key === "capacity" ? "1" : ".01";
      input.min = ["capacity", "amount_paid", "total_marks"].includes(key)
        ? input.step
        : "0";
    } else if (key === "email") input.type = "email";
    input.value = value ?? "";
  }
  input.name = key;
  input.required = !optional;
  return input;
}
function startDialog(title) {
  const dialog = $("dialog");
  $("dialog-title").textContent = title;
  const form = element("form"),
    error = element("p", undefined, "err");
  error.setAttribute("role", "alert");
  $("dialog-body").replaceChildren(form);
  if (!dialog.open) dialog.showModal();
  return { form, error };
}
function finishForm(form, error, save, label) {
  const footer = element("div", undefined, "formend"),
    submit = element("button", label, "primary");
  submit.type = "submit";
  footer.append(submit);
  form.append(error, footer);
  if (offline) {
    error.className = "read-only";
    submit.disabled = true;
    error.textContent =
      "Read-only snapshot. Open the local application to save.";
  }
  form.onsubmit = async (event) => {
    event.preventDefault();
    if (offline) return;
    submit.disabled = true;
    error.textContent = "";
    try {
      await save();
      $("dialog").close();
      await refresh();
      render();
      note("Saved successfully.");
    } catch (e) {
      if ($("dialog").open) error.textContent = e.message;
      else note(e.message, true);
    } finally {
      submit.disabled = false;
    }
  };
}
function openForm(kind, existing = null, prefill = {}) {
  const { form, error } = startDialog(
    (existing ? "Edit " : "Add ") + names[kind],
  );
  const inputs = {};
  for (const field of specs[kind]) {
    const optional = field.endsWith("?"),
      key = field.replace("?", ""),
      l = element(
        "label",
        human(key.replace(/_id$/, "")) +
          (["monthly_fee", "agreed_monthly_fee", "amount_paid"].includes(key)
            ? " (BDT)"
            : "") +
          (optional ? " (optional)" : ""),
      );
    inputs[key] = control(key, optional, existing?.[key] ?? prefill[key]);
    l.append(inputs[key]);
    form.append(l);
  }
  finishForm(
    form,
    error,
    async () => {
      const body = {};
      for (const [k, input] of Object.entries(inputs)) {
        const v = input.value;
        if (v === "") {
          if (existing) body[k] = null;
          continue;
        }
        body[k] =
          k.endsWith("_id") || k === "capacity"
            ? Number(v)
            : k === "billing_month"
              ? v + "-01"
              : v;
      }
      let endpoint = kind;
      if (existing) endpoint += "/" + existing[names[kind] + "_id"];
      if (kind === "payments") {
        endpoint = "invoices/" + body.invoice_id + "/payments";
        delete body.invoice_id;
      }
      await api(endpoint, existing ? "PATCH" : "POST", body);
    },
    existing ? "Save changes" : "Save " + names[kind],
  );
}
async function openRegister(kind, row) {
  const scoring = kind === "exams",
    id = scoring ? row.exam_id : row.session_id,
    detail = scoring ? "results" : "attendance",
    field = scoring ? "marks_obtained" : "attendance_status",
    route = kind + "/" + id + "/" + detail;
  const { form, error } = startDialog(
    scoring ? row.exam_name + " · scores" : row.batch_name + " · attendance",
  );
  try {
    const response = await api(route),
      inputs = [];
    form.append(
      element(
        "p",
        scoring
          ? "Total marks: " + row.total_marks
          : row.session_date + " · " + row.start_time,
      ),
    );
    for (const student of response.records) {
      const label = element("label", student.student_name);
      let input;
      if (student[field] !== null && student[field] !== undefined) {
        label.append(element("small", " · " + student[field] + " (recorded)"));
      } else {
        if (scoring) {
          input = element("input");
          input.type = "number";
          input.min = "0";
          input.max = row.total_marks;
          input.step = ".01";
          input.placeholder = "Pending";
        } else {
          input = element("select");
          for (const v of ["", "Present", "Absent", "Late", "Excused"])
            input.add(new Option(v || "Unmarked", v));
        }
        inputs.push([student.enrollment_id, input]);
        label.append(input);
      }
      form.append(label);
    }
    if (!inputs.length) {
      form.append(
        element(
          "p",
          response.records.length
            ? "All eligible records have been entered."
            : "No eligible enrollments.",
        ),
      );
      return;
    }
    finishForm(
      form,
      error,
      async () => {
        const records = inputs
          .filter(([, i]) => i.value !== "")
          .map(([id, i]) => ({ enrollment_id: id, [field]: i.value }));
        if (!records.length) throw Error("Enter at least one mark.");
        await api(route, "POST", { records });
      },
      "Save register",
    );
  } catch (e) {
    form.append(element("p", e.message, "err"));
  }
}
$("close-dialog").onclick = () => $("dialog").close();
(async () => {
  try {
    setupChrome();
    await refresh();
    $("connection").textContent = offline ? "Read-only preview" : "Connected";
    $("mode").textContent = offline ? "Demo workspace" : "ClassLedgerDB";
    $("mode").parentElement.parentElement.classList.add("ready");
    $("workspace").setAttribute("aria-busy", "false");
    $("global").disabled = false;
    render();
  } catch (e) {
    $("workspace").setAttribute("aria-busy", "false");
    $("connection").textContent = "Unavailable";
    note(e.message, true);
    $("workspace").append(button("Retry connection", () => location.reload()));
  }
})();
