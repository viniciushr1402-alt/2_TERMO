const { carregaDados } = require("./aula01");

function gerarRelatorioStatus(maquinas) {
    console.log("=== RELATORIO DO SUPERVISOR ===");

    console.log(`Total de maquinas cadastradas: ${maquinas.length}`);

    // O filter cria uma lista nova so com as maquinas que tao em manutencao
    const emManutencao = maquinas.filter((m) => m.status === "manutencao");
    console.log(`Maquinas em manutencao (${emManutencao.length}):`);
    // O foreach passa por cada item dessa lista filtrada pra mostrar no console
    emManutencao.forEach((m) => console.log(` - ID ${m.id}: ${m.nome}`));

    const setorUsinagem = maquinas.filter((m) => m.setor === 'Usinagem');
    console.log(`Maquinas no setor de Usinagem: ${setorUsinagem.length}`);
}

const lista = carregaDados();
gerarRelatorioStatus(lista);


//   Obs: Se bater aquela duvida do que algum comando faz nos proximos arquivos, e so voltar aqui no aula01 pra relembrar!