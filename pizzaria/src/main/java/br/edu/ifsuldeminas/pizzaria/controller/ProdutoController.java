package br.edu.ifsuldeminas.pizzaria.controller;

import java.util.List;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import br.edu.ifsuldeminas.pizzaria.model.Produto;
import br.edu.ifsuldeminas.pizzaria.service.ProdutoService;

@RestController
@RequestMapping("/api/produtos")
public class ProdutoController {

	private final ProdutoService produtoService;

	public ProdutoController(ProdutoService produtoService) {
		this.produtoService = produtoService;
	}

	// Cadastrar produto
	@PostMapping
	public Produto cadastrar(@RequestBody Produto produto) {
		return produtoService.salvar(produto);
	}

	// Listar todos os produtos
	@GetMapping
	public List<Produto> listarTodos() {
		return produtoService.listarTodos();
	}

	// Listar somente produtos disponíveis
	@GetMapping("/disponiveis")
	public List<Produto> listarDisponiveis() {
		return produtoService.listarDisponiveis();
	}

	// Buscar produto por ID
	@GetMapping("/{id:\\d+}")
	public ResponseEntity<Produto> buscarPorId(@PathVariable Integer id) {

		return produtoService.buscarPorId(id).map(ResponseEntity::ok).orElse(ResponseEntity.notFound().build());
	}

	// Atualizar produto
	@PutMapping("/{id:\\d+}")
	public ResponseEntity<Produto> atualizar(@PathVariable Integer id, @RequestBody Produto produto) {

		return produtoService.buscarPorId(id).map(produtoExistente -> {
			produto.setProdutoId(id);
			return ResponseEntity.ok(produtoService.salvar(produto));
		}).orElse(ResponseEntity.notFound().build());
	}

	// Excluir logicamente (desativar) produto
	@DeleteMapping("/{id:\\d+}")
	public ResponseEntity<Void> excluir(@PathVariable Integer id) {

		if (produtoService.buscarPorId(id).isEmpty()) {
			return ResponseEntity.notFound().build();
		}

		produtoService.excluir(id);

		return ResponseEntity.noContent().build();
	}

}