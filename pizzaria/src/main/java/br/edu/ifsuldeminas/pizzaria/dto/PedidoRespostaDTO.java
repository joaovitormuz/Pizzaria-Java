
package br.edu.ifsuldeminas.pizzaria.dto;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

public class PedidoRespostaDTO {

    private Integer pedidoId;
    private Integer clienteId;
    private String nomeCliente;
    private LocalDateTime dataHora;
    private String status;
    private BigDecimal precoTotal;
    private Integer tempoEstimado;
    private String tipoEntrega;
    private String enderecoEntrega;
    private Boolean estoqueBaixado;
    private List<ItemPedidoRespostaDTO> itens;

    public Integer getPedidoId() {
        return pedidoId;
    }

    public void setPedidoId(Integer pedidoId) {
        this.pedidoId = pedidoId;
    }

    public Integer getClienteId() {
        return clienteId;
    }

    public void setClienteId(Integer clienteId) {
        this.clienteId = clienteId;
    }

    public String getNomeCliente() {
        return nomeCliente;
    }

    public void setNomeCliente(String nomeCliente) {
        this.nomeCliente = nomeCliente;
    }

    public LocalDateTime getDataHora() {
        return dataHora;
    }

    public void setDataHora(LocalDateTime dataHora) {
        this.dataHora = dataHora;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public BigDecimal getPrecoTotal() {
        return precoTotal;
    }

    public void setPrecoTotal(BigDecimal precoTotal) {
        this.precoTotal = precoTotal;
    }

    public Integer getTempoEstimado() {
        return tempoEstimado;
    }

    public void setTempoEstimado(Integer tempoEstimado) {
        this.tempoEstimado = tempoEstimado;
    }

    public String getTipoEntrega() {
        return tipoEntrega;
    }

    public void setTipoEntrega(String tipoEntrega) {
        this.tipoEntrega = tipoEntrega;
    }

    public String getEnderecoEntrega() {
        return enderecoEntrega;
    }

    public void setEnderecoEntrega(String enderecoEntrega) {
        this.enderecoEntrega = enderecoEntrega;
    }

    public Boolean getEstoqueBaixado() {
        return estoqueBaixado;
    }

    public void setEstoqueBaixado(Boolean estoqueBaixado) {
        this.estoqueBaixado = estoqueBaixado;
    }

    public List<ItemPedidoRespostaDTO> getItens() {
        return itens;
    }

    public void setItens(List<ItemPedidoRespostaDTO> itens) {
        this.itens = itens;
    }
}
