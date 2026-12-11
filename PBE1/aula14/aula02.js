// Puxa a funcao que ta la dentro do arquivo aula01
const { carregaDados } = require('./aula01');

function buscarPorId(maquinas, id) {
    // O .find procura no array o primeiro item que bater com o id
    const encontrada = maquinas.find((m) => m.id === id);
    // Se nao achar nada devolve null em vez de undefined
    return encontrada ?? null;
}

const lista = carregaDados();

const busca1 = buscarPorId(lista, 2);
console.log("Busca ID 2:", busca1 ? busca1.nome : "Maquina nao encontrada.");

const busca2 = buscarPorId(lista, 99);
console.log("Busca ID 99:", busca2 ? busca2.nome : "Maquina nao encontrada.");

//   Obs: Se bater aquela duvida do que algum comando faz nos proximos arquivos, e so voltar aqui no aula01 pra relembrar!