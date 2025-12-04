// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract VulnerableDAO {
    mapping(address => uint256) public credit;

    // Função para depositar fundos na DAO
    function deposit() external payable {
        credit[msg.sender] += msg.value;
    }

    // A FUNÇÃO VULNERÁVEL
    function withdraw() external {
        uint256 amount = credit[msg.sender];
        require(amount > 0, "Nada a sacar");

        // 1. INTERAÇÃO: Envia o Ether (Passa o controle para o atacante)
        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "Erro ao enviar");

        // 2. EFEITO: Atualiza o saldo (Tarde demais!)
        credit[msg.sender] = 0;
    }

    // Helper para ver o saldo total do contrato
    function getBalance() external view returns (uint256) {
        return address(this).balance;
    }
}