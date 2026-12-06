package br.edu.ifsuldeminas.pizzaria.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import br.edu.ifsuldeminas.pizzaria.model.Pedido;

public interface PedidoRepository extends JpaRepository<Pedido, Integer> {

    List<Pedido> findByClienteUsuarioId(Integer clienteId);

    List<Pedido> findByStatus(String status);
}
