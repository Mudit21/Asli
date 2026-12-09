/* ASLI settings. Edit this file on GitHub; changes go live within a few minutes. */
window.ASLI_CONFIG = {
  /* Optional shared database (free Supabase project). With it, scans from every
     phone are counted together, so a copied code is caught on the second phone,
     and reports are collected in one place. Leave both blank to keep each
     phone's scan history on that phone only. See README, step 4.
     The anon key is meant to be public; NEVER put the service key here. */
  supabaseUrl: "",
  supabaseAnonKey: "",

  /* Where reports are emailed when no database is set up, e.g. "safety@yourbrand.com". */
  reportEmail: ""
};
