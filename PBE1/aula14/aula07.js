const fs = require('node:fs');
const path = require('node:path');

const lista = path.join(__dirname, 'maquinas.json');

function carregarDados() {
    if(!fs.existsSync(lista))
        return[];
    const texto = fs.readFileSync(lista, 'utf-8');
    if(!texto.trim()) return [];
    return JSON.parse(texto);
}
function salvarMaquinas(maquinas) {
    fs.writeFileSync(lista, JSON.stringify(maquinas, null, 2), 'utf-8');
}

function atualizarMaquina(id, dadosAtualizados) {
    const maquinas = carregarDados();
    // O findIndex acha a posicao exata da maquina na lista (devolve -1 se nao achar)
    const indice = maquinas.findIndex((m) => m.id === id);

    if (indice === -1) {
        console.warn(`[AVISO] Maquina com ID ${id} nao foi encontrada.`);
        return false;
    }
    // O in checa se mandaram um id novo; se for diferente, o delete arranca ele pra travar
    if('id' in dadosAtualizados && dadosAtualizados.id !== id) {
        console.warn("[SEGURANCA] Tentativa de alterar o ID bloqueada. O ID original foi mantido.");
        delete dadosAtualizados.id;
    }
    // Os tres pontos ... espalham os dados antigos e sobrescrevem so com o que veio de novo
    maquinas[indice] = {
        ...maquinas[indice],
        ...dadosAtualizados
    };
    salvarMaquinas(maquinas);
    console.log(`[SUCESSO] Maquina ID ${id} atualizada com sucesso`), maquinas[indice];
    return true;
}
console.log("Teste de atualizacao seguro")
atualizarMaquina(3, {
    setor: "Estampagem Pesada",
    status: "Manutencao",
    id: 888
});

// Obs: Se bater duvida dos comandos basicos de ler ou salvar arquivo, da uma olhada la no aula01