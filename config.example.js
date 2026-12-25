/* ================================================================
   KFSU Ortho Registry — connection settings (example)
   ----------------------------------------------------------------
   Copy this file to config.js and fill in your own values.
   1. Create a project at https://supabase.com
   2. Project Settings → API → copy "Project URL" and the "anon public" key
   3. Paste them below (keep the quotes).

   Leave them empty to run in DEMO MODE (records stay in this browser).
   Use only the anon key here. NEVER put the service_role key or the
   database password in this file or anywhere in this repository.
   ================================================================ */
window.KFSU_CONFIG = {
  SUPABASE_URL: "",
  SUPABASE_ANON_KEY: "",

  // Shown in the header and on printed slips / lists
  HOSPITAL_NAME: "Kafr El-Sheikh University Hospital",
  DEPARTMENT_NAME: "Orthopedic & Trauma Surgery Department",
  DEPARTMENT_NAME_AR: "قسم جراحة العظام والكسور",

  // Edit these lists to match your department
  THEATRES: ["OR 1", "OR 2", "OR 3", "Emergency OR"],
  SURGEONS: [] // e.g. ["Prof. A", "Dr. B"] — leave empty to type freely
};
