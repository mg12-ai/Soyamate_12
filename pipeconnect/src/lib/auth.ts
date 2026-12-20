import { supabase } from "./supabase";
// Vendors log in with an ID + password; the ID maps to an email like vendor1@pipeconnect.local
export const signIn = (loginId: string, password: string) =>
  supabase.auth.signInWithPassword({ email: `${loginId.toLowerCase()}@pipeconnect.local`, password });
export const signOut = () => supabase.auth.signOut();
