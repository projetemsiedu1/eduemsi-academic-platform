package ma.emsi.academic.repository;

import ma.emsi.academic.domain.entity.PfeCahierSeance;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface PfeCahierSeanceRepository extends JpaRepository<PfeCahierSeance, Long> {

    @EntityGraph(attributePaths = {"pfeProjet", "encadrant"})
    List<PfeCahierSeance> findByPfeProjetIdOrderByDateSeanceDescIdDesc(Long pfeProjetId);

    @EntityGraph(attributePaths = {"pfeProjet", "encadrant"})
    List<PfeCahierSeance> findByEncadrantIdOrderByDateSeanceDescIdDesc(Long encadrantId);

    long countByPfeProjetId(Long pfeProjetId);
}
