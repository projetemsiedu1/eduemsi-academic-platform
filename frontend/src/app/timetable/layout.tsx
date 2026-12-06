import type { Metadata } from "next";
import { Suspense, type ReactNode } from "react";
import { TimetableShell } from "@/components/timetable/TimetableShell";
export const metadata: Metadata = {
  title: "Responsable planning",
  robots: { index: false, follow: false },
};
export default function TimetableLayout({ children }: { children: ReactNode }) {
  return (
    <Suspense fallback={<main className="planning-access">Vérification de votre accès…</main>}>
      <TimetableShell>{children}</TimetableShell>
    </Suspense>
  );
}
