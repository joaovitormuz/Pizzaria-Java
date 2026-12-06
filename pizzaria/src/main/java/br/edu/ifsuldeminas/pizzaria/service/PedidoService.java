
package br.edu.ifsuldeminas.pizzaria.service;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import br.edu.ifsuldeminas.pizzaria.dto.ItemPedidoDTO;
import br.edu.ifsuldeminas.pizzaria.dto.ItemPedidoRespostaDTO;
import br.edu.ifsuldeminas.pizzaria.dto.PedidoDTO;
import br.edu.ifsuldeminas.pizzaria.dto.PedidoRespostaDTO;
import br.edu.ifsuldeminas.pizzaria.model.Cliente;
import br.edu.ifsuldeminas.pizzaria.model.ItemPedido;
import br.edu.ifsuldeminas.pizzaria.model.Pedido;
import br.edu.ifsuldeminas.pizzaria.model.Produto;
import br.edu.ifsuldeminas.pizzaria.repository.ClienteRepository;
import br.edu.ifsuldeminas.pizzaria.repository.ItemPedidoRepository;
import br.edu.ifsuldeminas.pizzaria.repository.PedidoRepository;
import br.edu.ifsuldeminas.pizzaria.repository.ProdutoRepository;

@Service
public class PedidoService {

	private final PedidoRepository pedidoRepository;
	private final ClienteRepository clienteRepository;
	private final ProdutoRepository produtoRepository;
	private final ItemPedidoRepository itemPedidoRepository;

	public PedidoService(PedidoRepository pedidoRepository, ClienteRepository clienteRepository,
			ProdutoRepository produtoRepository, ItemPedidoRepository itemPedidoRepository) {

		this.pedidoRepository = pedidoRepository;
		this.clienteRepository = clienteRepository;
		this.produtoRepository = produtoRepository;
		this.itemPedidoRepository = itemPedidoRepository;
	}

	// Converter Pedido para PedidoRespostaDTO
	@Transactional(readOnly = true)
	public PedidoRespostaDTO converterParaDTO(Pedido pedido) {

		PedidoRespostaDTO dto = new PedidoRespostaDTO();

		dto.setPedidoId(pedido.getPedidoId());
		dto.setClienteId(pedido.getCliente().getUsuarioId());
		dto.setNomeCliente(pedido.getCliente().getUsuario().getNome());
		dto.setDataHora(pedido.getDataHora());
		dto.setStatus(pedido.getStatus());
		dto.setPrecoTotal(pedido.getPrecoTotal());
		dto.setTempoEstimado(pedido.getTempoEstimado());
		dto.setTipoEntrega(pedido.getTipoEntrega());
		dto.setEnderecoEntrega(pedido.getEnderecoEntrega());
		dto.setEstoqueBaixado(pedido.getEstoqueBaixado());

		List<ItemPedidoRespostaDTO> itens = itemPedidoRepository.findByPedidoPedidoId(pedido.getPedidoId()).stream()
				.map(item -> {

					ItemPedidoRespostaDTO itemDTO = new ItemPedidoRespostaDTO();

					itemDTO.setItemId(item.getItemId());
					itemDTO.setProdutoId(item.getProduto().getProdutoId());
					itemDTO.setNomeProduto(item.getProduto().getNome());
					itemDTO.setQuantidade(item.getQuantidade());
					itemDTO.setPrecoUnitario(item.getPrecoUnitario());
					itemDTO.setSubtotal(item.getSubtotal());

					return itemDTO;
				}).collect(Collectors.toList());

		dto.setItens(itens);

		return dto;
	}

	// Cadastrar pedido com seus itens
	@Transactional
	public PedidoRespostaDTO salvar(PedidoDTO dados) {

		if (dados.getClienteId() == null) {
			throw new IllegalArgumentException("Informe o cliente do pedido.");
		}

		if (dados.getItens() == null || dados.getItens().isEmpty()) {
			throw new IllegalArgumentException("O pedido precisa ter pelo menos um item.");
		}

		Cliente cliente = clienteRepository.findById(dados.getClienteId())
				.orElseThrow(() -> new RuntimeException("Cliente não encontrado."));

		Pedido pedido = new Pedido();

		pedido.setCliente(cliente);
		pedido.setDataHora(java.time.LocalDateTime.now());
		pedido.setStatus("Pendente");

		pedido.setTempoEstimado(dados.getTempoEstimado() != null ? dados.getTempoEstimado() : 30);

		pedido.setTipoEntrega(dados.getTipoEntrega());
		pedido.setEnderecoEntrega(dados.getEnderecoEntrega());
		pedido.setEstoqueBaixado(false);
		pedido.setPrecoTotal(BigDecimal.ZERO);

		// Salva o pedido para gerar seu identificador
		pedido = pedidoRepository.save(pedido);

		BigDecimal precoTotal = BigDecimal.ZERO;

		// Cadastra os itens do pedido
		for (ItemPedidoDTO itemDTO : dados.getItens()) {

			if (itemDTO.getProdutoId() == null || itemDTO.getQuantidade() == null || itemDTO.getQuantidade() <= 0) {

				throw new IllegalArgumentException("Informe um produto e uma quantidade válida.");
			}

			Produto produto = produtoRepository.findById(itemDTO.getProdutoId())
					.orElseThrow(() -> new RuntimeException("Produto não encontrado."));

			if (!Boolean.TRUE.equals(produto.getDisponibilidade())) {
				throw new IllegalArgumentException("O produto " + produto.getNome() + " não está disponível.");
			}

			BigDecimal precoUnitario = produto.getPreco();

			if (precoUnitario == null || precoUnitario.signum() < 0) {
				throw new IllegalArgumentException("O produto possui um preço inválido.");
			}

			BigDecimal subtotal = precoUnitario.multiply(BigDecimal.valueOf(itemDTO.getQuantidade()));

			ItemPedido item = new ItemPedido();

			item.setPedido(pedido);
			item.setProduto(produto);
			item.setQuantidade(itemDTO.getQuantidade());
			item.setPrecoUnitario(precoUnitario);
			item.setSubtotal(subtotal);

			itemPedidoRepository.save(item);

			precoTotal = precoTotal.add(subtotal);
		}

		// Atualiza o preço total do pedido
		pedido.setPrecoTotal(precoTotal);

		Pedido pedidoSalvo = pedidoRepository.save(pedido);

		return converterParaDTO(pedidoSalvo);
	}

	// Listar todos os pedidos
	public List<Pedido> listarTodos() {
		return pedidoRepository.findAll();
	}

	// Buscar pedido por ID
	public Optional<Pedido> buscarPorId(Integer id) {
		return pedidoRepository.findById(id);
	}

	// Listar pedidos de um cliente
	public List<Pedido> listarPorCliente(Integer clienteId) {
		return pedidoRepository.findByClienteUsuarioId(clienteId);
	}

	// Listar pedidos por status
	public List<Pedido> listarPorStatus(String status) {
		return pedidoRepository.findByStatus(status);
	}

	// Atualizar pedido

	@Transactional
	public Optional<PedidoRespostaDTO> atualizar(Integer id, PedidoDTO dados) {

		return pedidoRepository.findById(id).map(pedido -> {

			if (dados.getItens() == null || dados.getItens().isEmpty()) {
				throw new IllegalArgumentException("O pedido precisa ter pelo menos um item.");
			}

			if (dados.getTipoEntrega() == null || dados.getEnderecoEntrega() == null) {
				throw new IllegalArgumentException("Informe o tipo de entrega e o endereço.");
			}

			pedido.setTempoEstimado(
					dados.getTempoEstimado() != null ? dados.getTempoEstimado() : pedido.getTempoEstimado());

			pedido.setTipoEntrega(dados.getTipoEntrega());
			pedido.setEnderecoEntrega(dados.getEnderecoEntrega());

			// Remove os itens antigos do pedido
			itemPedidoRepository.deleteAll(itemPedidoRepository.findByPedidoPedidoId(id));

			BigDecimal precoTotal = BigDecimal.ZERO;

			// Cadastra os novos itens
			for (ItemPedidoDTO itemDTO : dados.getItens()) {

				if (itemDTO.getProdutoId() == null || itemDTO.getQuantidade() == null || itemDTO.getQuantidade() <= 0) {

					throw new IllegalArgumentException("Informe um produto e uma quantidade válida.");
				}

				Produto produto = produtoRepository.findById(itemDTO.getProdutoId())
						.orElseThrow(() -> new RuntimeException("Produto não encontrado."));

				if (!Boolean.TRUE.equals(produto.getDisponibilidade())) {
					throw new IllegalArgumentException("O produto " + produto.getNome() + " não está disponível.");
				}

				BigDecimal precoUnitario = produto.getPreco();

				if (precoUnitario == null || precoUnitario.signum() < 0) {
					throw new IllegalArgumentException("O produto possui um preço inválido.");
				}

				BigDecimal subtotal = precoUnitario.multiply(BigDecimal.valueOf(itemDTO.getQuantidade()));

				ItemPedido item = new ItemPedido();
				item.setPedido(pedido);
				item.setProduto(produto);
				item.setQuantidade(itemDTO.getQuantidade());
				item.setPrecoUnitario(precoUnitario);
				item.setSubtotal(subtotal);

				itemPedidoRepository.save(item);

				precoTotal = precoTotal.add(subtotal);
			}

			pedido.setPrecoTotal(precoTotal);

			Pedido pedidoAtualizado = pedidoRepository.save(pedido);

			return converterParaDTO(pedidoAtualizado);
		});
	}

	// Excluir pedido e seus itens
	@Transactional
	public boolean excluir(Integer id) {

		if (!pedidoRepository.existsById(id)) {
			return false;
		}

		itemPedidoRepository.deleteAll(itemPedidoRepository.findByPedidoPedidoId(id));

		pedidoRepository.deleteById(id);

		return true;
	}
}
