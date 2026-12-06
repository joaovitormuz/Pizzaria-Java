
package br.edu.ifsuldeminas.pizzaria.service;

import java.util.List;
import java.util.Optional;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import br.edu.ifsuldeminas.pizzaria.model.Cliente;
import br.edu.ifsuldeminas.pizzaria.model.Usuario;
import br.edu.ifsuldeminas.pizzaria.model.Pedido;
import br.edu.ifsuldeminas.pizzaria.repository.ClienteRepository;
import br.edu.ifsuldeminas.pizzaria.repository.UsuarioRepository;
import br.edu.ifsuldeminas.pizzaria.repository.PedidoRepository;
import br.edu.ifsuldeminas.pizzaria.repository.ItemPedidoRepository;

@Service
public class ClienteService {

    private final ClienteRepository clienteRepository;
    private final UsuarioRepository usuarioRepository;
    private final PedidoRepository pedidoRepository;
    private final ItemPedidoRepository itemPedidoRepository;

    public ClienteService(
            ClienteRepository clienteRepository,
            UsuarioRepository usuarioRepository,
            PedidoRepository pedidoRepository,
            ItemPedidoRepository itemPedidoRepository) {

        this.clienteRepository = clienteRepository;
        this.usuarioRepository = usuarioRepository;
        this.pedidoRepository = pedidoRepository;
        this.itemPedidoRepository = itemPedidoRepository;
    }

    @Transactional
    public Cliente salvar(Usuario usuario) {
        Usuario usuarioSalvo = usuarioRepository.save(usuario);

        Cliente cliente = new Cliente();
        cliente.setUsuario(usuarioSalvo);

        return clienteRepository.save(cliente);
    }

    public List<Cliente> listarTodos() {
        return clienteRepository.findAll();
    }

    public Optional<Cliente> buscarPorId(Integer id) {
        return clienteRepository.findById(id);
    }

    @Transactional
    public Optional<Cliente> atualizar(Integer id, Usuario dados) {

        return clienteRepository.findById(id).map(cliente -> {

            Usuario usuario = cliente.getUsuario();

            usuario.setUsername(dados.getUsername());
            usuario.setNome(dados.getNome());
            usuario.setEmail(dados.getEmail());
            usuario.setNumeroTelefone(dados.getNumeroTelefone());
            usuario.setEndereco(dados.getEndereco());

            usuarioRepository.save(usuario);

            return cliente;
        });
    }

    @Transactional
    public boolean excluir(Integer id) {

        Optional<Cliente> resultado = clienteRepository.findById(id);

        if (resultado.isEmpty()) {
            return false;
        }

        Cliente cliente = resultado.get();

        // Busca todos os pedidos do cliente
        List<Pedido> pedidos = pedidoRepository.findByClienteUsuarioId(id);

        // Exclui os itens de cada pedido
        for (Pedido pedido : pedidos) {
            itemPedidoRepository.deleteAll(
                itemPedidoRepository.findByPedidoPedidoId(
                    pedido.getPedidoId()
                )
            );
        }

        // Exclui os pedidos do cliente
        pedidoRepository.deleteAll(pedidos);

        // Exclui o cadastro de Cliente
        clienteRepository.delete(cliente);

        // Exclui o Usuario associado
        usuarioRepository.deleteById(cliente.getUsuarioId());

        return true;
    }
}
