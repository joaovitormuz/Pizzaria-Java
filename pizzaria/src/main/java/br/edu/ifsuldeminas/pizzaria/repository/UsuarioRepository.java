package br.edu.ifsuldeminas.pizzaria.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import br.edu.ifsuldeminas.pizzaria.model.Usuario;

public interface UsuarioRepository extends JpaRepository<Usuario, Integer> {

}