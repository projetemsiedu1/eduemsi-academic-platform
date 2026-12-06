"use client";
import Image from "next/image";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import {
  LayoutDashboard,
  Layers,
  Users,
  GraduationCap,
  Sliders,
  X,
  LogOut,
  ArrowLeft,
  BookOpen,
  UserCheck,
  ShieldCheck,
  Award,
} from "lucide-react";
import { logout, roleLabel, type AcademicUser } from "@/lib/auth";
import { useTimetable } from "@/context/TimetableContext";

export function TimetableSidebar({
  user,
  onCloseMobile,
}: {
  user?: AcademicUser | null;
  onCloseMobile?: () => void;
}) {
  const pathname = usePathname(),
    router = useRouter();
  const { verificationReport } = useTimetable();
  const role = user?.role ?? "";
  const isPlanningAdmin = ["ROLE_SUPER_ADMIN", "ROLE_RESPONSABLE_PLANNING"].includes(role);

  const allLinks = [
    { href: "/timetable", label: "Vue d’ensemble", icon: LayoutDashboard, roles: ["ROLE_SUPER_ADMIN", "ROLE_RESPONSABLE_PLANNING"] },
    { href: "/timetable/resources", label: "Ressources académiques", icon: Layers, roles: ["ROLE_SUPER_ADMIN", "ROLE_RESPONSABLE_PLANNING"] },
    { href: "/timetable/groups", label: "Planning des groupes", icon: Users, roles: ["ROLE_SUPER_ADMIN", "ROLE_RESPONSABLE_PLANNING"] },
    { href: "/timetable/teachers", label: "Planning des enseignants", icon: GraduationCap, roles: ["ROLE_SUPER_ADMIN", "ROLE_RESPONSABLE_PLANNING"] },
    { href: "/timetable/constraints", label: "Planifier les cours", icon: Sliders, roles: ["ROLE_SUPER_ADMIN", "ROLE_RESPONSABLE_PLANNING"] },
    { href: "/timetable/exams", label: "Planning des examens", icon: BookOpen, roles: ["ROLE_SUPER_ADMIN", "ROLE_RESPONSABLE_PLANNING"] },
    { href: "/timetable/pfe", label: "PFE & Soutenances", icon: Award, roles: ["ROLE_SUPER_ADMIN", "ROLE_RESPONSABLE_PLANNING", "ROLE_RESPONSABLE_PFE", "ROLE_RESPONSABLE_FILIERE"] },
    { href: "/timetable/student", label: "Espace Étudiant", icon: UserCheck, roles: ["ROLE_SUPER_ADMIN", "ROLE_RESPONSABLE_PLANNING", "ROLE_ETUDIANT"] },
    { href: "/timetable/teacher", label: "Espace Enseignant", icon: ShieldCheck, roles: ["ROLE_SUPER_ADMIN", "ROLE_RESPONSABLE_PLANNING", "ROLE_PROFESSEUR_PERMANENT", "ROLE_PROFESSEUR_VACATAIRE"] },
  ];

  const links = role ? allLinks.filter((l) => l.roles.includes(role)) : allLinks;

  return (
    <aside className="planning-sidebar">
      <div className="planning-brand">
        <Image
          src="/brand/univora-horizontal.png"
          alt="Univora"
          width={230}
          height={62}
          priority
        />
        {onCloseMobile && (
          <button onClick={onCloseMobile} aria-label="Fermer la navigation">
            <X size={20} />
          </button>
        )}
      </div>
      <p className="planning-workspace-name">
        {user ? roleLabel(user.role) : "Espace académique"}
      </p>
      <nav aria-label="Planification">
        {links.map((link) => (
          <Link
            key={link.href}
            href={link.href}
            onClick={onCloseMobile}
            aria-current={pathname === link.href ? "page" : undefined}
          >
            <link.icon size={18} />
            <span>{link.label}</span>
            {isPlanningAdmin &&
              link.href.endsWith("/constraints") &&
              verificationReport.conflits.length > 0 && (
                <span className="planning-count">
                  {verificationReport.conflits.length}
                </span>
              )}
          </Link>
        ))}
      </nav>
      <div className="planning-sidebar-bottom">
        {isPlanningAdmin && (
          <p>
            {verificationReport.totalSeancesVerifiees} séances ·{" "}
            {verificationReport.conflits.length} anomalies détectées
          </p>
        )}
        <Link href="/dashboard">
          <ArrowLeft size={16} />
          Mon espace
        </Link>
        <button
          onClick={() => {
            logout();
            router.replace("/login");
          }}
        >
          <LogOut size={16} />
          Se déconnecter
        </button>
      </div>
    </aside>
  );
}
