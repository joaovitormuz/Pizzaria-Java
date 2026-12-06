package br.edu.ifsuldeminas.pizzaria.service;

import java.util.List;
import java.util.Optional;

import org.springframework.stereotype.Service;

import br.edu.ifsuldeminas.pizzaria.model.Produto;
import br.edu.ifsuldeminas.pizzaria.repository.ProdutoRepository;

@Service
public class ProdutoService {

    private final ProdutoRepository produtoRepository;

    public ProdutoService(ProdutoRepository produtoRepository) {
        this.produtoRepository = produtoRepository;
    }

    public Produto salvar(Produto produto) {
        return produtoRepository.save(produto);
    }

    public List<Produto> listarTodos() {
        return produtoRepository.findAll();
    }

    public List<Produto> listarDisponiveis() {
        return produtoRepository.findByDisponibilidadeTrue();
    }

    public Optional<Produto> buscarPorId(Integer id) {
        return produtoRepository.findById(id);
    }

    
    // Excluir por Deletar
   // public void excluir(Integer id) {
   //     produtoRepository.deleteById(id);
   // }
    
    // Excluir por Flag
    public void excluir(Integer id) {
        produtoRepository.findById(id).ifPresent(produto -> {
            produto.setDisponibilidade(false);
            produtoRepository.save(produto);
        });
    }
}