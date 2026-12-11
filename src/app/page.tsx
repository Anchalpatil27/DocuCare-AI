"use client";

import { ChangeEvent, FormEvent, useRef, useState } from "react";

type Section = "Overview" | "My health" | "Documents" | "Appointments" | "AI assistant" | "Privacy";
type IconName =
  | "grid"
  | "heart"
  | "file"
  | "calendar"
  | "sparkles"
  | "lock"
  | "search"
  | "bell"
  | "chevron"
  | "arrow"
  | "plus"
  | "clock"
  | "more"
  | "upload"
  | "mic"
  | "send"
  | "shield"
  | "check"
  | "close"
  | "download"
  | "activity"
  | "pill"
  | "stethoscope"
  | "message"
  | "trash"
  | "menu";

const iconPaths: Record<IconName, string> = {
  grid: "M3 3h7v7H3z M14 3h7v7h-7z M14 14h7v7h-7z M3 14h7v7H3z",
  heart: "M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.7l-1.1-1.1a5.5 5.5 0 0 0-7.8 7.8l1.1 1.1L12 21l7.8-7.5 1.1-1.1a5.5 5.5 0 0 0-.1-7.8Z",
  file: "M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z M14 2v6h6 M8 13h8 M8 17h8",
  calendar: "M8 2v4 M16 2v4 M3 10h18 M5 4h14a2 2 0 0 1 2 2v14H3V6a2 2 0 0 1 2-2Z M8 14h.01 M12 14h.01 M16 14h.01",
  sparkles: "m12 3 1.9 5.8L20 11l-6.1 2.2L12 19l-1.9-5.8L4 11l6.1-2.2L12 3Z M19 14l1.1 2.9L23 18l-2.9 1.1L19 22l-1.1-2.9L15 18l2.9-1.1L19 14Z",
  lock: "M5 11h14v10H5z M8 11V7a4 4 0 0 1 8 0v4",
  search: "m21 21-4.3-4.3 M19 10.5a8.5 8.5 0 1 1-17 0 8.5 8.5 0 0 1 17 0Z",
  bell: "M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9 M10 21h4",
  chevron: "m9 18 6-6-6-6",
  arrow: "M7 17 17 7 M7 7h10v10",
  plus: "M12 5v14 M5 12h14",
  clock: "M12 22a10 10 0 1 0 0-20 10 10 0 0 0 0 20Z M12 6v6l4 2",
  more: "M5 12h.01 M12 12h.01 M19 12h.01",
  upload: "M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4 M17 8l-5-5-5 5 M12 3v12",
  mic: "M12 2a3 3 0 0 0-3 3v7a3 3 0 0 0 6 0V5a3 3 0 0 0-3-3Z M19 10v2a7 7 0 0 1-14 0v-2 M12 19v3 M8 22h8",
  send: "m22 2-7 20-4-9-9-4 20-7ZM22 2 11 13",
  shield: "M12 22s8-4 8-11V5l-8-3-8 3v6c0 7 8 11 8 11Z M9 12l2 2 4-4",
  check: "m5 12 4 4L19 6",
  close: "M18 6 6 18 M6 6l12 12",
  download: "M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4 M7 10l5 5 5-5 M12 15V3",
  activity: "M22 12h-4l-3 9L9 3l-3 9H2",
  pill: "m10.5 20.5 10-10a6.36 6.36 0 0 0-9-9l-10 10a6.36 6.36 0 0 0 9 9Z M8.5 8.5l7 7",
  stethoscope: "M6 3v5a4 4 0 0 0 8 0V3 M4 3h4 M12 3h4 M10 12v2a6 6 0 0 0 12 0v-2 M22 12a2 2 0 1 0 0 4 2 2 0 0 0 0-4Z",
  message: "M21 11.5a8.4 8.4 0 0 1-.9 3.8 8.5 8.5 0 0 1-7.6 4.7 8.4 8.4 0 0 1-3.8-.9L3 21l1.9-5.7a8.4 8.4 0 0 1-.9-3.8 8.5 8.5 0 0 1 4.7-7.6 8.4 8.4 0 0 1 3.8-.9h.5a8.5 8.5 0 0 1 8 8v.5Z",
  trash: "M3 6h18 M8 6V4h8v2 M19 6l-1 14H6L5 6 M10 11v5 M14 11v5",
  menu: "M4 6h16 M4 12h16 M4 18h16",
};

function Icon({ name, size = 20 }: { name: IconName; size?: number }) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="1.7"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      <path d={iconPaths[name]} />
    </svg>
  );
}

type Appointment = {
  id: number;
  doctor: string;
  specialty: string;
  date: string;
  time: string;
  initials: string;
  color: string;
};

type DocumentItem = {
  id: number;
  name: string;
  kind: string;
  date: string;
  summary: string;
};

type ChatMessage = { from: "assistant" | "you"; text: string };

const initialAppointments: Appointment[] = [
  {
    id: 1,
    doctor: "Dr. Maya Patel",
    specialty: "Primary care",
    date: "Example date",
    time: "Example time",
    initials: "MP",
    color: "lavender",
  },
  {
    id: 2,
    doctor: "Dr. James Wilson",
    specialty: "Cardiology",
    date: "Example date",
    time: "Example time",
    initials: "JW",
    color: "mint",
  },
];

const initialDocuments: DocumentItem[] = [
  {
    id: 1,
    name: "Annual checkup results",
    kind: "Lab results",
    date: "Sample record",
    summary: "Your sample record is ready. Upload a text file to preview a local, non-AI summary.",
  },
  {
    id: 2,
    name: "Prescription — Vitamin D",
    kind: "Prescription",
    date: "Sample record",
    summary: "Sample prescription record. Confirm medication instructions with your care team.",
  },
  {
    id: 3,
    name: "Cardiology visit notes",
    kind: "Visit summary",
    date: "Sample record",
    summary: "Sample visit record. This demo does not contain real medical advice.",
  },
];

const navigation: { name: Section; icon: IconName }[] = [
  { name: "Overview", icon: "grid" },
  { name: "My health", icon: "heart" },
  { name: "Documents", icon: "file" },
  { name: "Appointments", icon: "calendar" },
  { name: "AI assistant", icon: "sparkles" },
];

const assistantSuggestions = [
  "Help me prepare for my appointment",
  "Explain a health term in simple words",
  "What should I ask my doctor?",
];

function getAssistantReply(message: string) {
  const prompt = message.toLowerCase();
  if (prompt.includes("appointment") || prompt.includes("prepare") || prompt.includes("doctor")) {
    return "A helpful starting point is to write down your main concern, when it began, any changes you have noticed, and the questions you want answered. Bring your medication list and relevant records. Your clinician can give advice tailored to you.";
  }
  if (prompt.includes("document") || prompt.includes("lab") || prompt.includes("result")) {
    return "I can help you organize questions about a document, but I can’t interpret test results or diagnose a condition. Ask your clinician what each result means for you, whether anything needs follow-up, and when you should expect an update.";
  }
  if (prompt.includes("symptom") || prompt.includes("pain") || prompt.includes("feel")) {
    return "I’m not able to assess symptoms or determine what is causing them. If you’re concerned, contact a qualified healthcare professional. For a life-threatening emergency, contact your local emergency services now.";
  }
  return "I can help you prepare questions for your care team and organize health information. I can’t diagnose conditions, interpret results, or recommend treatment. What would you like to prepare for your clinician?";
}

export default function Home() {
  const [activeSection, setActiveSection] = useState<Section>("Overview");
  const [appointments, setAppointments] = useState(initialAppointments);
  const [documents, setDocuments] = useState(initialDocuments);
  const [showAppointmentForm, setShowAppointmentForm] = useState(false);
  const [showUpload, setShowUpload] = useState(false);
  const [toast, setToast] = useState("");
  const [mobileNavOpen, setMobileNavOpen] = useState(false);
  const [chatInput, setChatInput] = useState("");
  const [messages, setMessages] = useState<ChatMessage[]>([
    {
      from: "assistant",
      text: "Hi Alex! I’m your health organization companion. I can help you prepare for appointments and organize questions for your care team. I’m not a doctor and can’t provide diagnosis or treatment.",
    },
  ]);
  const [listening, setListening] = useState(false);
  const fileInput = useRef<HTMLInputElement>(null);
  const recognition = useRef<SpeechRecognitionLike | null>(null);
  const toastTimeout = useRef<ReturnType<typeof setTimeout> | null>(null);

  function notify(message: string) {
    setToast(message);
    if (toastTimeout.current) clearTimeout(toastTimeout.current);
    toastTimeout.current = setTimeout(() => setToast(""), 3200);
  }

  function navigate(section: Section) {
    setActiveSection(section);
    setMobileNavOpen(false);
  }

  function addAppointment(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const formData = new FormData(event.currentTarget);
    const doctor = String(formData.get("doctor") || "").trim();
    const specialty = String(formData.get("specialty") || "").trim();
    const date = String(formData.get("date") || "");
    const time = String(formData.get("time") || "");
    if (!doctor || !specialty || !date || !time) {
      notify("Please complete each appointment field.");
      return;
    }

    setAppointments((current) => [
      ...current,
      {
        id: Date.now(),
        doctor,
        specialty,
        date: new Date(`${date}T00:00:00`).toLocaleDateString(undefined, {
          month: "short",
          day: "numeric",
        }),
        time,
        initials: doctor
          .replace(/^Dr\.\s*/i, "")
          .split(/\s+/)
          .slice(0, 2)
          .map((part) => part[0]?.toUpperCase() ?? "")
          .join(""),
        color: "peach",
      },
    ]);
    setShowAppointmentForm(false);
    event.currentTarget.reset();
    notify("Appointment added to this demo session.");
  }

  async function handleUpload(event: ChangeEvent<HTMLInputElement>) {
    const file = event.target.files?.[0];
    if (!file) return;
    if (file.size > 5 * 1024 * 1024) {
      notify("Choose a file smaller than 5 MB.");
      event.target.value = "";
      return;
    }
    const extension = file.name.split(".").pop()?.toLowerCase();
    if (!["txt", "pdf"].includes(extension ?? "")) {
      notify("For this demo, upload a .txt or .pdf file.");
      event.target.value = "";
      return;
    }

    let summary = "PDF preview is unavailable in this demo. No file was uploaded or stored.";
    if (extension === "txt") {
      try {
        const content = await file.text();
        const excerpt = content.trim().replace(/\s+/g, " ").slice(0, 360);
        summary = excerpt
          ? `Local text preview (not AI-generated): ${excerpt}${content.trim().length > 360 ? "…" : ""}`
          : "This text file is empty. No summary was created.";
      } catch {
        notify("We couldn't read this text file. Please try another file.");
        event.target.value = "";
        return;
      }
    }
    setDocuments((current) => [
      {
        id: Date.now(),
        name: file.name,
        kind: extension === "pdf" ? "PDF document" : "Text document",
        date: "Just now",
        summary,
      },
      ...current,
    ]);
    setShowUpload(false);
    event.target.value = "";
    notify("Document preview added to this session only.");
  }

  function submitMessage(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const text = chatInput.trim();
    if (!text) return;
    const reply = getAssistantReply(text);
    setMessages((current) => [...current, { from: "you", text }, { from: "assistant", text: reply }]);
    setChatInput("");
    if ("speechSynthesis" in window) {
      window.speechSynthesis.cancel();
      window.speechSynthesis.speak(new SpeechSynthesisUtterance(reply));
    }
  }

  function startVoiceInput() {
    const BrowserRecognition = window.SpeechRecognition ?? window.webkitSpeechRecognition;
    if (!BrowserRecognition) {
      notify("Voice input is not supported in this browser. You can type instead.");
      return;
    }
    if (listening) {
      recognition.current?.stop();
      setListening(false);
      return;
    }
    const instance = new BrowserRecognition();
    instance.lang = "en-US";
    instance.interimResults = false;
    instance.onresult = (event) => {
      const transcript = event.results[0]?.[0]?.transcript;
      if (transcript) setChatInput((current) => `${current}${current ? " " : ""}${transcript}`);
    };
    instance.onerror = () => {
      setListening(false);
      notify("Voice input stopped. You can type your message instead.");
    };
    instance.onend = () => setListening(false);
    recognition.current = instance;
    setListening(true);
    instance.start();
  }

  function clearDemoData() {
    setDocuments(initialDocuments);
    setAppointments(initialAppointments);
    setMessages([
      {
        from: "assistant",
        text: "Hi Alex! I’m your health organization companion. I can help you prepare for appointments and organize questions for your care team. I’m not a doctor and can’t provide diagnosis or treatment.",
      },
    ]);
    notify("Demo session data cleared.");
  }

  return (
    <div className="app-shell">
      {mobileNavOpen && <button className="mobile-backdrop" onClick={() => setMobileNavOpen(false)} aria-label="Close navigation" />}
      <aside className={`sidebar ${mobileNavOpen ? "sidebar-open" : ""}`}>
        <a className="brand" href="#" onClick={() => navigate("Overview")}>
          <span className="brand-mark"><Icon name="heart" size={21} /></span>
          <span>wellnest<span className="brand-dot">.</span></span>
        </a>
        <div className="workspace-label">YOUR SPACE</div>
        <nav className="main-nav" aria-label="Main navigation">
          {navigation.map((item) => (
            <button
              key={item.name}
              className={`nav-item ${activeSection === item.name ? "nav-active" : ""}`}
              onClick={() => navigate(item.name)}
            >
              <Icon name={item.icon} size={19} />
              <span>{item.name}</span>
              {item.name === "AI assistant" && <span className="nav-new">NEW</span>}
            </button>
          ))}
        </nav>
        <div className="sidebar-bottom">
          <div className="sidebar-help">
            <div className="help-icon"><Icon name="shield" size={18} /></div>
            <strong>Your health, your control</strong>
            <p>This demo keeps entries in the current browser session.</p>
            <button onClick={() => navigate("Privacy")}>Privacy details <Icon name="arrow" size={13} /></button>
          </div>
          <button className={`nav-item ${activeSection === "Privacy" ? "nav-active" : ""}`} onClick={() => navigate("Privacy")}>
            <Icon name="lock" size={19} /><span>Privacy &amp; security</span>
          </button>
          <button className="profile-button" onClick={() => notify("Demo profile: Alex Morgan")}>
            <span className="avatar">AM</span>
            <span className="profile-text"><strong>Alex Morgan</strong><small>Personal account</small></span>
            <Icon name="more" size={20} />
          </button>
        </div>
      </aside>

      <main className="main-area">
        <header className="topbar">
          <button className="mobile-menu icon-button" aria-label="Open navigation" onClick={() => setMobileNavOpen(true)}><Icon name="menu" /></button>
          <div className="breadcrumb"><span>Workspace</span><Icon name="chevron" size={15} /><strong>{activeSection}</strong></div>
          <div className="topbar-actions">
            <div className="search-field"><Icon name="search" size={17} /><input aria-label="Search" placeholder="Search anything..." onKeyDown={(event) => { if (event.key === "Enter") notify("Search is not connected in this demo."); }} /><kbd>⌘ K</kbd></div>
            <button className="icon-button notification-button" aria-label="Notifications" onClick={() => notify("You’re all caught up.")}><Icon name="bell" size={19} /><i /></button>
            <span className="topbar-divider" />
            <button className="top-avatar" aria-label="Profile" onClick={() => notify("Demo profile: Alex Morgan")}>AM</button>
          </div>
        </header>

        <div className="content">
          {activeSection === "Overview" && (
            <>
              <div className="welcome-row">
                <div>
                  <div className="eyebrow"><span className="eyebrow-dot" /> YOUR HEALTH, ALL IN ONE PLACE</div>
                  <h1>Good morning, Alex <span className="wave">✳</span></h1>
                  <p className="subtitle">Your health journey, all in one calm place.</p>
                </div>
                <button className="button button-primary" onClick={() => { navigate("Appointments"); setShowAppointmentForm(true); }}><Icon name="plus" size={17} /> Book an appointment</button>
              </div>

              <section className="hero-card">
                <div className="hero-copy">
                  <span className="hero-tag"><Icon name="sparkles" size={14} /> YOUR PERSONAL HEALTH COMPANION</span>
                  <h2>Better care starts<br />with feeling <em>informed.</em></h2>
                  <p>Keep your health details together and feel ready for every conversation with your care team.</p>
                  <button className="hero-button" onClick={() => navigate("AI assistant")}>Meet your assistant <Icon name="arrow" size={15} /></button>
                </div>
                <div className="hero-art" aria-hidden="true">
                  <div className="art-orbit orbit-one" /><div className="art-orbit orbit-two" />
                  <div className="art-sun"><Icon name="heart" size={34} /></div>
                  <div className="art-card art-card-top"><span className="mini-heart"><Icon name="heart" size={15} /></span><span><b>Care, made personal</b><small>Your health at a glance</small></span></div>
                  <div className="art-card art-card-bottom"><span className="mini-check"><Icon name="check" size={15} /></span><span><b>One step at a time</b><small>You’re doing great</small></span></div>
                  <span className="art-sparkle sparkle-a">✳</span><span className="art-sparkle sparkle-b">✦</span>
                </div>
              </section>

              <div className="section-heading">
                <div><h2>Your health snapshot</h2><p>A quick look at what matters today</p></div>
                <button className="text-button" onClick={() => navigate("My health")}>View health records <Icon name="arrow" size={15} /></button>
              </div>
              <section className="stats-grid">
                <article className="stat-card">
                  <div className="stat-top"><span className="stat-icon peach-icon"><Icon name="heart" size={18} /></span><span className="stat-menu"><Icon name="more" size={18} /></span></div>
                  <span className="stat-label">HEALTH SCORE</span><div className="stat-value">Good <span className="status-pill">↗ On track</span></div>
                  <div className="stat-caption">Based on your recent activity</div><div className="stat-progress"><span /></div>
                </article>
                <article className="stat-card">
                  <div className="stat-top"><span className="stat-icon blue-icon"><Icon name="activity" size={18} /></span><span className="stat-menu"><Icon name="more" size={18} /></span></div>
                  <span className="stat-label">RECENT CHECK-IN</span><div className="stat-value">Feeling well <span className="tiny-emoji">☺</span></div>
                  <div className="stat-caption">Last updated yesterday</div><button className="inline-link" onClick={() => notify("Check-ins are a demo-only preview.")}>Update check-in <Icon name="arrow" size={12} /></button>
                </article>
                <article className="stat-card">
                  <div className="stat-top"><span className="stat-icon green-icon"><Icon name="pill" size={18} /></span><span className="stat-menu"><Icon name="more" size={18} /></span></div>
                  <span className="stat-label">MEDICATIONS</span><div className="stat-value">2 <span className="stat-unit">active</span></div>
                  <div className="stat-caption">Next reminder at 8:00 PM</div><button className="inline-link" onClick={() => navigate("My health")}>View medications <Icon name="arrow" size={12} /></button>
                </article>
              </section>

              <div className="dashboard-columns">
                <section className="panel appointments-panel">
                  <div className="panel-header"><div><h2>Upcoming appointments</h2><p>Your next steps in care</p></div><button className="round-add" aria-label="Add appointment" onClick={() => { navigate("Appointments"); setShowAppointmentForm(true); }}><Icon name="plus" size={17} /></button></div>
                  <div className="appointment-list">
                    {appointments.slice(0, 2).map((appointment) => <AppointmentRow key={appointment.id} appointment={appointment} />)}
                  </div>
                  <button className="panel-footer-link" onClick={() => navigate("Appointments")}>See all appointments <Icon name="arrow" size={14} /></button>
                </section>
                <section className="panel assistant-panel">
                  <div className="assistant-header"><span className="assistant-orb"><Icon name="sparkles" size={19} /></span><span className="online-dot" /></div>
                  <span className="assistant-kicker">HERE WHEN YOU NEED IT</span>
                  <h2>A little clarity<br />goes a long way.</h2>
                  <p>Questions about your health journey? Let’s get them ready for your care team.</p>
                  <button className="assistant-cta" onClick={() => navigate("AI assistant")}>Chat with your assistant <Icon name="arrow" size={14} /></button>
                  <span className="assistant-disclaimer">Not a substitute for professional medical advice.</span>
                </section>
              </div>

              <div className="section-heading documents-heading">
                <div><h2>Recently added</h2><p>Your health documents, organized</p></div>
                <button className="text-button" onClick={() => navigate("Documents")}>All documents <Icon name="arrow" size={15} /></button>
              </div>
              <section className="panel recent-documents">
                {documents.slice(0, 2).map((document) => <DocumentRow key={document.id} document={document} onClick={() => { navigate("Documents"); notify("Select a document to view its preview."); }} />)}
              </section>
              <p className="demo-notice"><Icon name="shield" size={14} /> Demo only · Sample health information · Not for clinical use</p>
            </>
          )}

          {activeSection === "My health" && (
            <PageSection title="My health" subtitle="Your health information, organized in one place.">
              <div className="notice-card"><Icon name="shield" size={19} /><span><strong>Sample data only.</strong> These example values are not real health records or medical advice.</span></div>
              <div className="stats-grid health-stats">
                <article className="stat-card"><span className="stat-label">BLOOD PRESSURE</span><div className="stat-value">118 / 76 <span className="stat-unit">mmHg</span></div><div className="stat-caption">Example reading</div></article>
                <article className="stat-card"><span className="stat-label">HEART RATE</span><div className="stat-value">72 <span className="stat-unit">bpm</span></div><div className="stat-caption">Example reading</div></article>
                <article className="stat-card"><span className="stat-label">SLEEP</span><div className="stat-value">7h 40m</div><div className="stat-caption">Example average · Last 7 days</div></article>
              </div>
              <section className="panel detail-panel"><div className="panel-header"><div><h2>Medications</h2><p>Example list — confirm all medication details with your clinician</p></div><span className="count-badge">2 active</span></div>
                <div className="med-row"><span className="med-icon"><Icon name="pill" /></span><span><strong>Vitamin D3</strong><small>1000 IU · Once daily</small></span><span className="med-time">8:00 PM</span></div>
                <div className="med-row"><span className="med-icon blue-med"><Icon name="pill" /></span><span><strong>Omega-3</strong><small>1000 mg · Once daily</small></span><span className="med-time">With breakfast</span></div>
              </section>
              <section className="panel detail-panel"><div className="panel-header"><div><h2>Care team</h2><p>Your example care contacts</p></div><button className="text-button" onClick={() => navigate("Appointments")}>Appointments <Icon name="arrow" size={14} /></button></div>
                <AppointmentRow appointment={initialAppointments[0]} />
              </section>
              <p className="demo-notice"><Icon name="shield" size={14} /> Demo only · Sample health information · Not for clinical use</p>
            </PageSection>
          )}

          {activeSection === "Documents" && (
            <PageSection title="Health documents" subtitle="Keep important documents easy to find and ready for your next visit.">
              <div className="document-actions"><div className="notice-card compact-notice"><Icon name="lock" size={18} /><span>Files stay in this browser session. They are never uploaded or saved.</span></div><button className="button button-primary" onClick={() => setShowUpload(true)}><Icon name="upload" size={17} /> Add document</button></div>
              <section className="panel document-library">
                <div className="library-toolbar"><div><h2>All documents <span className="count-badge">{documents.length}</span></h2><p>Sample records and items added this session</p></div><span className="filter-label">Recently added <Icon name="chevron" size={14} /></span></div>
                {documents.map((document) => <DocumentRow key={document.id} document={document} onClick={() => notify(document.summary)} />)}
              </section>
              <div className="notice-card note-card"><Icon name="sparkles" size={18} /><span><strong>About document summaries</strong><br />Text files get a short local excerpt only. This demo does not use AI, extract PDF text, or send your files anywhere.</span></div>
            </PageSection>
          )}

          {activeSection === "Appointments" && (
            <PageSection title="Appointments" subtitle="Stay on top of your care with a clear view of what’s next.">
              <div className="appointment-toolbar"><div className="notice-card compact-notice"><Icon name="calendar" size={18} /><span>Example appointments are not connected to a clinic or booking service.</span></div><button className="button button-primary" onClick={() => setShowAppointmentForm(true)}><Icon name="plus" size={17} /> Add appointment</button></div>
              {showAppointmentForm && <form className="panel appointment-form" onSubmit={addAppointment}>
                <div className="form-heading"><div><h2>New appointment</h2><p>Add a reminder to this browser session.</p></div><button type="button" className="icon-button" aria-label="Close form" onClick={() => setShowAppointmentForm(false)}><Icon name="close" size={18} /></button></div>
                <label>Doctor or provider<input name="doctor" placeholder="e.g. Dr. Maya Patel" required maxLength={80} /></label>
                <label>Specialty<input name="specialty" placeholder="e.g. Primary care" required maxLength={80} /></label>
                <div className="form-split"><label>Date<input name="date" type="date" required /></label><label>Time<input name="time" type="time" required /></label></div>
                <button className="button button-primary" type="submit"><Icon name="check" size={16} /> Save appointment</button>
              </form>}
              <section className="panel full-appointments"><div className="panel-header"><div><h2>Upcoming</h2><p>{appointments.length} appointments in this session</p></div></div>
                {appointments.map((appointment) => <AppointmentRow key={appointment.id} appointment={appointment} />)}
              </section>
              <p className="demo-notice"><Icon name="shield" size={14} /> Demo only · Appointments are not sent to any provider</p>
            </PageSection>
          )}

          {activeSection === "AI assistant" && (
            <PageSection title="Your care companion" subtitle="A helpful place to prepare questions for your healthcare team.">
              <div className="assistant-safety"><Icon name="shield" size={18} /><span><strong>Supportive, not a substitute for care.</strong> This demo uses simple sample responses and can’t diagnose, interpret results, or recommend treatment. For emergencies, contact local emergency services.</span></div>
              <section className="panel chat-panel">
                <div className="chat-top"><span className="assistant-orb"><Icon name="sparkles" size={17} /></span><div><strong>Wellnest assistant</strong><small><span className="online-dot" /> Available for general support</small></div><span className="demo-tag">DEMO</span></div>
                <div className="chat-messages" aria-live="polite">
                  {messages.map((message, index) => <div key={index} className={`chat-message ${message.from === "you" ? "user-message" : ""}`}><span className="chat-avatar">{message.from === "you" ? "AM" : <Icon name="sparkles" size={15} />}</span><div><small>{message.from === "you" ? "You" : "Wellnest assistant"}</small><p>{message.text}</p></div></div>)}
                </div>
                {messages.length === 1 && <div className="suggestion-list">{assistantSuggestions.map((suggestion) => <button key={suggestion} onClick={() => setChatInput(suggestion)}>{suggestion}<Icon name="arrow" size={13} /></button>)}</div>}
                <form className="chat-composer" onSubmit={submitMessage}><button type="button" className={`voice-button ${listening ? "voice-listening" : ""}`} aria-label={listening ? "Stop voice input" : "Start voice input"} onClick={startVoiceInput}><Icon name="mic" size={18} /></button><input value={chatInput} onChange={(event) => setChatInput(event.target.value)} placeholder={listening ? "Listening… speak now" : "Ask a question or prepare for a visit…"} aria-label="Message the assistant" /><button className="send-button" type="submit" disabled={!chatInput.trim()} aria-label="Send message"><Icon name="send" size={17} /></button></form>
                <div className="chat-footnote"><Icon name="lock" size={12} /> Demo messages stay in this browser session. Avoid entering sensitive information.</div>
              </section>
            </PageSection>
          )}

          {activeSection === "Privacy" && (
            <PageSection title="Privacy & security" subtitle="Understand what this demo does — and does not — do with your information.">
              <div className="privacy-hero"><span className="privacy-shield"><Icon name="shield" size={30} /></span><div><h2>Designed for a private demo</h2><p>This prototype does not send health information to a server.</p></div></div>
              <section className="panel privacy-list">
                <PrivacyRow title="Session-only information" text="Demo appointments, messages, and document previews live in browser memory and disappear when you refresh or close the tab." />
                <PrivacyRow title="Documents are not uploaded" text="Text files are read locally for a short excerpt. PDFs are not processed. Files are not stored or transmitted." />
                <PrivacyRow title="No sign-in or encryption layer" text="This prototype has no authentication, database, or production-grade security controls. Do not enter real patient information." />
                <PrivacyRow title="No medical decision support" text="Assistant replies are simple demo text, not generated by a clinical AI model, and are not diagnosis or treatment." />
              </section>
              <section className="panel clear-data-panel"><div><h2>Clear this session</h2><p>Restore the sample appointments, documents, and assistant chat.</p></div><button className="button button-danger" onClick={clearDemoData}><Icon name="trash" size={16} /> Clear demo data</button></section>
              <p className="demo-notice"><Icon name="shield" size={14} /> Before real patient use: add reviewed authentication, server-side authorization, encryption, audited storage, and a compliant healthcare provider/infrastructure.</p>
            </PageSection>
          )}
        </div>
      </main>

      {showUpload && <div className="modal-backdrop" role="presentation" onMouseDown={(event) => { if (event.target === event.currentTarget) setShowUpload(false); }}>
        <div className="modal-card" role="dialog" aria-modal="true" aria-labelledby="upload-title">
          <div className="modal-heading"><div><span className="modal-icon"><Icon name="upload" size={19} /></span><h2 id="upload-title">Add a document</h2></div><button className="icon-button" aria-label="Close dialog" onClick={() => setShowUpload(false)}><Icon name="close" /></button></div>
          <p>Choose a small text or PDF file to preview in this browser session. Nothing is uploaded or saved.</p>
          <input ref={fileInput} className="hidden-input" type="file" accept=".txt,.pdf,text/plain,application/pdf" onChange={handleUpload} />
          <button className="upload-dropzone" onClick={() => fileInput.current?.click()}><span className="upload-icon"><Icon name="upload" size={21} /></span><strong>Click to choose a file</strong><small>TXT or PDF · up to 5 MB</small></button>
          <p className="modal-footnote"><Icon name="lock" size={13} /> Text files are previewed locally. PDF text extraction is not available in this demo.</p>
        </div>
      </div>}
      {toast && <div className="toast" role="status"><Icon name="check" size={16} />{toast}</div>}
    </div>
  );
}

function AppointmentRow({ appointment }: { appointment: Appointment }) {
  return <div className="appointment-row">
    <span className={`doctor-avatar ${appointment.color}`}>{appointment.initials}</span>
    <span className="appointment-info"><strong>{appointment.doctor}</strong><small>{appointment.specialty}</small></span>
    <span className="appointment-time"><strong>{appointment.date}</strong><small><Icon name="clock" size={12} /> {appointment.time}</small></span>
    <button className="appointment-more" aria-label={`More about ${appointment.doctor}`} title="Sample appointment"><Icon name="more" size={19} /></button>
  </div>;
}

function DocumentRow({ document, onClick }: { document: DocumentItem; onClick: () => void }) {
  return <button className="document-row" onClick={onClick}>
    <span className="doc-icon"><Icon name="file" size={18} /></span>
    <span className="document-info"><strong>{document.name}</strong><small>{document.kind} <span>·</span> {document.date}</small></span>
    <span className="doc-status"><span /> Ready</span><Icon name="chevron" size={17} />
  </button>;
}

function PageSection({ title, subtitle, children }: { title: string; subtitle: string; children: React.ReactNode }) {
  return <div className="page-section"><div className="page-title"><div><div className="eyebrow"><span className="eyebrow-dot" /> YOUR WELLNEST SPACE</div><h1>{title}</h1><p className="subtitle">{subtitle}</p></div></div>{children}</div>;
}

function PrivacyRow({ title, text }: { title: string; text: string }) {
  return <div className="privacy-row"><span className="privacy-check"><Icon name="check" size={16} /></span><div><strong>{title}</strong><p>{text}</p></div></div>;
}

type SpeechRecognitionLike = {
  lang: string;
  interimResults: boolean;
  onresult: ((event: { results: ArrayLike<ArrayLike<{ transcript: string }>> }) => void) | null;
  onerror: (() => void) | null;
  onend: (() => void) | null;
  start: () => void;
  stop: () => void;
};

declare global {
  interface Window {
    SpeechRecognition?: new () => SpeechRecognitionLike;
    webkitSpeechRecognition?: new () => SpeechRecognitionLike;
  }
}
