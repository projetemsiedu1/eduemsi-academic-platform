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
import { logout, roleHomePath, roleLabel } from "@/lib/auth";
import { useTimetable } from "@/context/TimetableContext";

const PLANNER_ROLES = ["ROLE_SUPER_ADMIN", "ROLE_RESPONSABLE_PLANNING"];

export function TimetableSidebar({
  userRole = "",
  onCloseMobile,
}: {
  userRole?: string;
  onCloseMobile?: () => void;
}) {
  const pathname = usePathname(),
    router = useRouter();
  const { verificationReport, isPlanningEnabled } = useTimetable();
  const isPlanner = !userRole || PLANNER_ROLES.includes(userRole);
  const homePath = roleHomePath(userRole);
  const links = [
    { href: "/timetable", label: "Vue d’ensemble", icon: LayoutDashboard, plannerOnly: true },
    {
      href: "/timetable/resources",
      label: "Ressources académiques",
      icon: Layers,
      plannerOnly: true,
    },
    { href: "/timetable/groups", label: "Planning des groupes", icon: Users, plannerOnly: true },
    {
      href: "/timetable/teachers",
      label: "Planning des enseignants",
      icon: GraduationCap,
      plannerOnly: true,
    },
    {
      href: "/timetable/constraints",
      label: "Planifier les cours",
      icon: Sliders,
      plannerOnly: true,
    },
    {
      href: "/timetable/exams",
      label: "Planning des examens",
      icon: BookOpen,
      plannerOnly: true,
    },
    {
      href: "/timetable/pfe",
      label: "PFE & Soutenances",
      icon: Award,
      roles: ["ROLE_SUPER_ADMIN", "ROLE_RESPONSABLE_PLANNING", "ROLE_RESPONSABLE_PFE", "ROLE_RESPONSABLE_FILIERE"],
    },
    {
      href: "/timetable/student",
      label: "Mon Espace Étudiant",
      icon: UserCheck,
      roles: ["ROLE_ETUDIANT"],
    },
    {
      href: "/timetable/teacher",
      label: "Mon Espace Enseignant",
      icon: ShieldCheck,
      roles: ["ROLE_PROFESSEUR_PERMANENT", "ROLE_PROFESSEUR_VACATAIRE"],
    },
  ].filter((link) => {
    if (isPlanner) return link.plannerOnly || (link.roles?.includes(userRole) ?? false);
    if (link.plannerOnly) return false;
    return link.roles ? link.roles.includes(userRole) : false;
  });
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
        {userRole ? roleLabel(userRole) : "Responsable planning"}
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
            {link.href.endsWith("/constraints") &&
              verificationReport.conflits.length > 0 && (
                <span className="planning-count">
                  {verificationReport.conflits.length}
                </span>
              )}
          </Link>
        ))}
      </nav>
      <div className="planning-sidebar-bottom">
        {isPlanningEnabled && (
          <p>
            {verificationReport.totalSeancesVerifiees} séances ·{" "}
            {verificationReport.conflits.length} anomalies détectées
          </p>
        )}
        {pathname !== homePath && (
          <Link href={homePath}>
            <ArrowLeft size={16} />
            Mon espace
          </Link>
        )}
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
