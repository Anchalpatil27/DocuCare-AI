# Wellnest — AI Healthcare Companion concept

Wellnest is a responsive Next.js prototype for a patient-facing health companion. It brings health organization, document previews, appointment reminders, and an assistant-style conversation into one dashboard.

The Flutter Web app is in [flutter_app/](./flutter_app/). See its [README](./flutter_app/README.md) for setup and run instructions. The Next.js app remains here as a reference.

## Run locally

Requirements: Node.js 20.9 or newer.

```bash
npm install
npm run dev
```

Open [http://localhost:3000](http://localhost:3000). To check the production build:

```bash
npm run lint
npm run build
npm start
```

## Prototype features

- **Health overview:** example health snapshot, sample medications, recent documents, and upcoming appointments.
- **Document library:** add a `.txt` or `.pdf` file up to 5 MB. Text is read in the browser and shown as a short excerpt, not an AI-generated medical summary. PDFs are listed but not extracted.
- **Appointment assistant:** add appointment reminders for the current browser session. They are not sent to a clinic or calendar.
- **Voice interaction:** optional browser speech recognition and speech synthesis where supported. Typed chat remains available.
- **Health companion chat:** deterministic sample replies that help prepare questions for a clinician. It is not connected to an AI model and does not diagnose, interpret results, or recommend treatment.
- **Privacy view:** explains the limits of this prototype and lets you reset its in-memory sample state.

## Important privacy and clinical limitations

This is a **demo, not a production healthcare service**. Do not enter real patient information or upload actual medical records. There is no authentication, server-side authorization, database, encryption-at-rest, audit logging, clinic integration, AI provider, or HIPAA/regulatory compliance assessment. User-added documents, appointments, and chat messages stay in React memory for the open page session and are cleared on refresh or tab close. Uploaded file contents are read locally and are not persisted or sent to a server.

Before any real patient use, establish the applicable privacy and clinical requirements with qualified professionals; implement and independently review authentication, authorization, secure storage and transmission, retention/deletion, audit controls, incident response, and vendor agreements; and validate all AI or clinical workflows with qualified clinicians. Never present generated output as a diagnosis or substitute for emergency or professional care.

## Stack

- Next.js App Router, React, and TypeScript
- CSS with responsive layouts
- Browser File API and optional Web Speech APIs
