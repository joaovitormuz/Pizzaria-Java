package br.edu.ifsuldeminas.pizzaria.repository;

import org.springframework.data.jpa.repository.JpaRepository;

import br.edu.ifsuldeminas.pizzaria.model.Cliente;

public interface ClienteRepository extends JpaRepository<Cliente, Integer> {

}
