const fs = require('node:fs');
const path = require('node:path');
// const { salvarMaquinas } = require('./aula04');

const lista = path.join(__dirname, 'maquinas.json');

function carregarDados() {
    if (!fs.existsSync(lista)) {
        return[];
    }
    const texto = fs.readFileSync(lista, 'utf-8');
    if (!texto.trim()) {
        return[];
    }
    return JSON.parse(texto);

    function salvarMaquinas(maquinas) {
        fs.writeFileSync(lista, JSON.stringify(maquinas, null, 2), 'utf-8');
    }
}

const {carregarDados} = require("./aula01");

function adicionarMaquinaComValidacao(novaMaquina) {
    const maquinas = carregarDados();

    // Verificar se existe o mesmo ID:
    const idJaExiste = maquinas.some((m) => m.id === novaMaquina.id);
    // some = Todo o array

    if (idJaExiste) {
        console.error(`[Erro] Operacao cancelada: Já existe uma maquina com o ID ${novaMaquina.id}.`)
        return false
    }
    maquinas.push(novaMaquina);
    salvarMaquinas(maquinas);
    console.log(`[SUCESSO] Maquina '${novaMaquina.nome}' adicionada com sucesso!`);
    return true;
}

// Teste de gravação
adicionarMaquinaComValidacao({id: 1, nome: "Torno", setor: "Usinagem", status: "Operacional"}); // Deve Falhar
adicionarMaquinaComValidacao({id: 5, nome: "Guilhotina Hidraulica", setor: "Corte", status: "Operacional"}) // Deve salvar