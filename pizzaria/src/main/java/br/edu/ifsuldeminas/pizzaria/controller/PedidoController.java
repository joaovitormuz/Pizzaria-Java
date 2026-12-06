
package br.edu.ifsuldeminas.pizzaria.controller;

import java.util.List;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import br.edu.ifsuldeminas.pizzaria.dto.PedidoDTO;
import br.edu.ifsuldeminas.pizzaria.dto.PedidoRespostaDTO;
import br.edu.ifsuldeminas.pizzaria.service.PedidoService;

@RestController
@RequestMapping("/api/pedidos")
public class PedidoController {

    private final PedidoService pedidoService;

    public PedidoController(PedidoService pedidoService) {
        this.pedidoService = pedidoService;
    }

    // Cadastrar pedido
    @PostMapping
    public PedidoRespostaDTO cadastrar(@RequestBody PedidoDTO pedidoDTO) {
        return pedidoService.salvar(pedidoDTO);
    }

    // Listar todos os pedidos
    @GetMapping
    public List<PedidoRespostaDTO> listarTodos() {
        return pedidoService.listarTodos()
                .stream()
                .map(pedidoService::converterParaDTO)
                .toList();
    }

    // Buscar pedido por ID
    @GetMapping("/{id:\\d+}")
    public ResponseEntity<PedidoRespostaDTO> buscarPorId(
            @PathVariable Integer id) {

        return pedidoService.buscarPorId(id)
                .map(pedidoService::converterParaDTO)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    // Listar pedidos de um cliente
    @GetMapping("/cliente/{clienteId}")
    public List<PedidoRespostaDTO> listarPorCliente(
            @PathVariable Integer clienteId) {

        return pedidoService.listarPorCliente(clienteId)
                .stream()
                .map(pedidoService::converterParaDTO)
                .toList();
    }

    // Listar pedidos por status
    @GetMapping("/status/{status}")
    public List<PedidoRespostaDTO> listarPorStatus(
            @PathVariable String status) {

        return pedidoService.listarPorStatus(status)
                .stream()
                .map(pedidoService::converterParaDTO)
                .toList();
    }

    // Atualizar pedido e seus itens
    @PutMapping("/{id:\\d+}")
    public ResponseEntity<PedidoRespostaDTO> atualizar(
            @PathVariable Integer id,
            @RequestBody PedidoDTO pedidoDTO) {

        return pedidoService.atualizar(id, pedidoDTO)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    // Excluir pedido e seus itens
    @DeleteMapping("/{id:\\d+}")
    public ResponseEntity<Void> excluir(@PathVariable Integer id) {

        if (!pedidoService.excluir(id)) {
            return ResponseEntity.notFound().build();
        }

        return ResponseEntity.noContent().build();
    }
}
