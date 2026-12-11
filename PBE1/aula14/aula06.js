const fs = require('node:fs');
const path = require('node:path');

const lista = path.join(__dirname, 'maquinas.json');

function carregarDados() {
    if (!fs.existsSync(lista)) return [];
    const texto = fs.readFileSync(lista, 'utf-8');
    if(!texto.trim()) return [];
    return JSON.parse(texto);
}
function salvarMaquinas(maquinas) {
    fs.writeFileSync(lista, JSON.stringify(maquinas, null, 2), 'utf-8');
}

function atualizarStatus (id, novoStatus) {
    const maquinas = carregarDados();

    // O find busca o objeto direto na lista 
    const maquina = maquinas.find((m) => novoStatus.id === id);

    if (!maquina) {
        console.warn(`[AVISO] Maquina com ID ${id} nao foi encontrada`);
        return false;
    }
    const statusAnterior = maquina.status;
    // Como maquina aponta pro item dentro do array mudar aqui ja altera a lista toda na memoria
    maquina.status = novoStatus;

    // Salva a lista atualizada de volta no arquivo json
    salvarMaquinas(maquinas);
    console.log(`[SUCESSO] Maqiona ID ${id} alterada: '${statusAnterior}-> '${novoStatus}'`);
    return true;
}

console.log("=== Teste exercicio 6: Atualizar Status ===");
atualizarStatus(2, "operacional"); //Atualiza a  máquina ID 2
atualizarStatus(999, "operacional"); //Testa um ID não existente


//   Obs: Se bater aquela duvida do que algum comando faz nos proximos arquivos, e so voltar aqui no aula01 pra relembrar!