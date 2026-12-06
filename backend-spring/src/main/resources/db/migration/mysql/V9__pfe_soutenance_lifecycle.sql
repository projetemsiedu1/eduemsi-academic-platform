-- ====================================================================
-- EMSI ACADEMIC PLATFORM - FLYWAY V9
-- CYCLE DE VIE COMPLET PFE & SOUTENANCES :
-- AVANT STAGE -> DURANT STAGE (ENCADREMENT + CAHIER + RAPPORTS V1/V2)
-- -> AVANT SOUTENANCE (RECOMMANDATION RAPPORTEUR/EXAMINATEUR/ANCIEN PRESIDENT)
-- -> SOUTENANCE -> APRES SOUTENANCE (FIN STAGE)
-- ====================================================================

-- 1. Ancienneté des professeurs (pour recommandation Président parmi les anciens profs)
ALTER TABLE enseignants
    ADD COLUMN anciennete_annees INT NOT NULL DEFAULT 5;

UPDATE enseignants SET anciennete_annees = 16 WHERE nom = 'Abod';
UPDATE enseignants SET anciennete_annees = 14 WHERE nom = 'Tazi';
UPDATE enseignants SET anciennete_annees = 10 WHERE nom = 'Benassou';
UPDATE enseignants SET anciennete_annees = 6  WHERE nom = 'Alami' AND prenom = 'Karim';

INSERT INTO enseignants (matricule, nom, prenom, email, telephone, specialite, grade, anciennete_annees, type_contrat, heures_contractuelles_semaine)
SELECT 'ENS-PERM-05', 'Alami', 'Amine', 'amine.alami@emsi.ma', '0661000005', 'Génie Logiciel, IA & Systèmes Distribués', 'Professeur Habilité (HDR)', 12, 'PERMANENT', 18
WHERE NOT EXISTS (SELECT 1 FROM enseignants WHERE email = 'amine.alami@emsi.ma');

INSERT INTO enseignants (matricule, nom, prenom, email, telephone, specialite, grade, anciennete_annees, type_contrat, heures_contractuelles_semaine)
SELECT 'ENS-VAC-06', 'Kadiri', 'Yassine', 'yassine.kadiri@emsi.ma', '0661000006', 'Cybersécurité, Réseaux & Cloud', 'Docteur', 4, 'VACATAIRE', 12
WHERE NOT EXISTS (SELECT 1 FROM enseignants WHERE email = 'yassine.kadiri@emsi.ma');

-- 2. Cycle de vie PFE & Stage sur pfe_projets
ALTER TABLE pfe_projets
    ADD COLUMN phase_courante VARCHAR(40) NOT NULL DEFAULT 'AVANT_STAGE',
    ADD COLUMN encadrant_academique_id BIGINT NULL,
    ADD COLUMN frequence_encadrement VARCHAR(30) NULL DEFAULT 'HEBDO_30MIN',
    ADD COLUMN doc_convention_url VARCHAR(500) NULL,
    ADD COLUMN doc_assurance_url VARCHAR(500) NULL,
    ADD COLUMN doc_fiche_descriptive_url VARCHAR(500) NULL,
    ADD COLUMN encadrant_entreprise_nom VARCHAR(150) NULL,
    ADD COLUMN encadrant_entreprise_email VARCHAR(150) NULL,
    ADD COLUMN encadrant_entreprise_tel VARCHAR(50) NULL,
    ADD COLUMN statut_verif_stage VARCHAR(30) NOT NULL DEFAULT 'NON_SOUMIS',
    ADD COLUMN commentaire_verif_stage TEXT NULL,
    ADD COLUMN date_verif_stage DATETIME NULL,
    ADD COLUMN verifie_par VARCHAR(120) NULL,
    ADD COLUMN deadline_rapport_v1 DATE NULL,
    ADD COLUMN deadline_rapport_v2 DATE NULL,
    ADD COLUMN rapport_v1_titre VARCHAR(255) NULL,
    ADD COLUMN rapport_v1_url VARCHAR(500) NULL,
    ADD COLUMN rapport_v1_contenu TEXT NULL,
    ADD COLUMN rapport_v1_depose_le DATETIME NULL,
    ADD COLUMN rapport_v1_remarques TEXT NULL,
    ADD COLUMN rapport_v2_titre VARCHAR(255) NULL,
    ADD COLUMN rapport_v2_url VARCHAR(500) NULL,
    ADD COLUMN rapport_v2_contenu TEXT NULL,
    ADD COLUMN rapport_v2_depose_le DATETIME NULL,
    ADD COLUMN rapport_v2_envoye_gmail BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN rapport_v2_envoye_gmail_le DATETIME NULL,
    ADD COLUMN rapport_v2_destinataire_gmail VARCHAR(255) NULL,
    ADD COLUMN remarques_rapporteur TEXT NULL,
    ADD COLUMN remarques_rapporteur_envoyees_le DATETIME NULL,
    ADD COLUMN remarques_rapporteur_envoyees_a VARCHAR(255) NULL,
    ADD COLUMN fin_stage_validee BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN commentaire_fin_stage TEXT NULL,
    ADD COLUMN date_cloture_stage DATETIME NULL,
    ADD CONSTRAINT fk_pfe_encadrant_academique FOREIGN KEY (encadrant_academique_id) REFERENCES enseignants(id) ON DELETE SET NULL;

-- 3. Cahier d'encadrement (séances 30min/sem ou 1h/15j, mois 8 exclu, mois 9+ vérif rapport)
CREATE TABLE IF NOT EXISTS pfe_cahier_seances (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    pfe_projet_id BIGINT NOT NULL,
    encadrant_id BIGINT NOT NULL,
    date_seance DATE NOT NULL,
    heure_debut VARCHAR(10) DEFAULT '10:00',
    duree_minutes INT NOT NULL DEFAULT 30,
    frequence VARCHAR(30) NOT NULL DEFAULT 'HEBDO_30MIN',
    mode_seance VARCHAR(40) NOT NULL DEFAULT 'SUIVI_PROJET',
    travail_realise TEXT NOT NULL,
    remarques_encadrant TEXT NULL,
    prochaines_etapes TEXT NULL,
    etudiant_present BOOLEAN NOT NULL DEFAULT TRUE,
    version BIGINT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_cahier_pfe FOREIGN KEY (pfe_projet_id) REFERENCES pfe_projets(id) ON DELETE CASCADE,
    CONSTRAINT fk_cahier_encadrant FOREIGN KEY (encadrant_id) REFERENCES enseignants(id) ON DELETE RESTRICT,
    INDEX idx_cahier_pfe (pfe_projet_id),
    INDEX idx_cahier_encadrant (encadrant_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. Seed d'un projet complet pour l'étudiant démo (Anas Benjelloun) encadré par Amine Alami (prof_permanent)
INSERT INTO pfe_projets (
    filiere_id, titre, resume, technologies_cles, binome_etudiants, statut, phase_courante,
    origine, entreprise_accueil, etudiant1_id, encadrant_souhaite_id, encadrant_academique_id,
    frequence_encadrement, doc_convention_url, doc_assurance_url, doc_fiche_descriptive_url,
    encadrant_entreprise_nom, encadrant_entreprise_email, encadrant_entreprise_tel,
    statut_verif_stage, commentaire_verif_stage, date_verif_stage, verifie_par,
    deadline_rapport_v1, deadline_rapport_v2,
    rapport_v1_titre, rapport_v1_url, rapport_v1_contenu, rapport_v1_depose_le
)
SELECT
    (SELECT id FROM filieres ORDER BY id LIMIT 1),
    'Plateforme IA de Détection de Fraudes & Scoring Temps Réel',
    'Conception et déploiement d''une architecture distribuée Kafka, Spring Boot 3 et modèles Machine Learning pour détecter les anomalies transactionnelles bancaires.',
    'Java, Spring Boot, Kafka, Python, Scikit-Learn, Docker',
    'Anas Benjelloun',
    'EN_ATTENTE_JURY',
    'DURANT_STAGE',
    'STAGE_ENTREPRISE',
    'Attijariwafa Bank Digital',
    (SELECT id FROM etudiants WHERE email = 'anas.benjelloun@emsi.ma' ORDER BY id LIMIT 1),
    (SELECT id FROM enseignants WHERE email = 'amine.alami@emsi.ma' ORDER BY id LIMIT 1),
    (SELECT id FROM enseignants WHERE email = 'amine.alami@emsi.ma' ORDER BY id LIMIT 1),
    'HEBDO_30MIN',
    'convention_stage_benjelloun_awb.pdf',
    'attestation_assurance_2026_benjelloun.pdf',
    'fiche_descriptive_pfe_awb.pdf',
    'Karim Mansouri',
    'k.mansouri@attijariwafa.com',
    '0661223344',
    'VALIDE',
    'Dossier complet et convention signée par l''entreprise et l''école.',
    NOW(),
    'resp_pfe',
    '2026-09-10',
    '2026-09-25',
    'Rapport PFE V1 - Architecture & Modélisation',
    'rapport_v1_benjelloun.pdf',
    'Chapitre 1 : Contexte bancaire et enjeux temps réel. Chapitre 2 : Architecture microservices Spring Boot 3 et Apache Kafka. Chapitre 3 : Pipeline Python Machine Learning et scoring anti-fraude avec Docker.',
    NOW()
WHERE EXISTS (SELECT 1 FROM etudiants WHERE email = 'anas.benjelloun@emsi.ma')
  AND EXISTS (SELECT 1 FROM enseignants WHERE email = 'amine.alami@emsi.ma')
  AND NOT EXISTS (
      SELECT 1 FROM pfe_projets p
      JOIN etudiants e ON p.etudiant1_id = e.id
      WHERE e.email = 'anas.benjelloun@emsi.ma'
  );

-- Mettre à jour les projets existants de démo pour leur assigner un encadrant académique et des documents vérifiés
UPDATE pfe_projets
SET phase_courante = 'AVANT_SOUTENANCE',
    statut_verif_stage = 'VALIDE',
    encadrant_academique_id = COALESCE(encadrant_academique_id, encadrant_souhaite_id),
    frequence_encadrement = 'QUINZAINE_1H',
    doc_convention_url = COALESCE(doc_convention_url, 'convention_stage_validee.pdf'),
    doc_assurance_url = COALESCE(doc_assurance_url, 'assurance_stage_2026.pdf'),
    doc_fiche_descriptive_url = COALESCE(doc_fiche_descriptive_url, 'fiche_descriptive_stage.pdf'),
    deadline_rapport_v1 = COALESCE(deadline_rapport_v1, '2026-09-10'),
    deadline_rapport_v2 = COALESCE(deadline_rapport_v2, '2026-09-25')
WHERE encadrant_academique_id IS NULL AND encadrant_souhaite_id IS NOT NULL;

-- 5. Seed de séances du cahier d'encadrement (hors mois 8, dont 1 en mois 9 pour vérif rapport)
INSERT INTO pfe_cahier_seances (
    pfe_projet_id, encadrant_id, date_seance, heure_debut, duree_minutes, frequence,
    mode_seance, travail_realise, remarques_encadrant, prochaines_etapes, etudiant_present
)
SELECT
    p.id,
    p.encadrant_academique_id,
    '2026-07-15',
    '10:00',
    30,
    'HEBDO_30MIN',
    'SUIVI_PROJET',
    'Cadrage de l''architecture Spring Boot + Kafka et validation du schéma de données.',
    'Très bonne maîtrise technique. Penser à ajouter les tests d''intégration.',
    'Implémenter le consommateur Kafka et préparer le benchmark ML.',
    TRUE
FROM pfe_projets p
WHERE p.encadrant_academique_id IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM pfe_cahier_seances c WHERE c.pfe_projet_id = p.id)
LIMIT 1;

INSERT INTO pfe_cahier_seances (
    pfe_projet_id, encadrant_id, date_seance, heure_debut, duree_minutes, frequence,
    mode_seance, travail_realise, remarques_encadrant, prochaines_etapes, etudiant_present
)
SELECT
    p.id,
    p.encadrant_academique_id,
    '2026-09-08',
    '14:00',
    30,
    'HEBDO_30MIN',
    'VERIFICATION_RAPPORT',
    'Revue du plan détaillé et vérification du chapitre 2 & 3 de la V1 du rapport.',
    'Corriger la mise en page des diagrammes UML et détailler les métriques F1-score avant dépôt V2.',
    'Déposer la version V2 finale avant la deadline du 25/09.',
    TRUE
FROM pfe_projets p
WHERE p.encadrant_academique_id IS NOT NULL
  AND (SELECT COUNT(*) FROM pfe_cahier_seances c WHERE c.pfe_projet_id = p.id) = 1
LIMIT 1;
