const busca = require('./aula01')

function buscarPorId(maquinas, id) {
    const encontrada = maquinas.find((m) => m.id === id);
    return encontrada ?? null;
}

const lista = carregarDados();

const busca1 = buscarPorId(lista, 2);
console.log("Busca ID 2:", busca1 ? busca1.nome : "Maquina nao encontrada.");

const busca2 = buscarPorId(lista, 99);
console.log("Busca ID 99:", busca2 ? busca2.nome : "Maquina nao encontrada.");


// *(Nota: Para que este ficheiro `aula2.js` funcione sem erros ao executar `carregarDados()`, certifica-te de que a função `carregarDados` está definida ou importada no topo deste ficheiro, e que devolve uma lista/array válido mesmo quando o ficheiro `maquinas.json` existe.)*