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

function removerMaquina(id) {
    const maquinas = carregarDados();
    // O findIndex acha a posicao exata da maquina na lista (devolve -1 se nao achar)
    const indice = maquinas.findIndex((m) => m.id === id);

    if (indice === -1) {
        console.warn(`[AVISO] Nenhuma maquina encontrada com o ID ${id}. Nada a ser removido`)  
        return false;
    }
    // O splice arranca 1 item direto da posicao encontrada e os colchetes [ ] ja pegam esse item removido
    const [maquinaRemovida] = maquinas.splice(indice, 1);

    salvarMaquinas(maquinas);
    console.log(`[SUCESSO] Maquina '${maquinaRemovida.nome}' (ID: ${maquinaRemovida.id}) foi excluida`);
    return true

}
// Teste
console.log("Teste - Remover Maquina");
removerMaquina(5); //Remove a maquina 5
removerMaquina(999); //Tenta remover um ID inexistente

// Remove um item a partir do índice encontrado
const [maquinaRemovida] = MAQUINAS.SPLICE(INDICE,1);

// Obs: Se bater duvida dos comandos basicos de ler ou salvar arquivo, da uma olhada la no aula01