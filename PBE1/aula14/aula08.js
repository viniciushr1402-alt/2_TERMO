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
// Script para exclusão de registros
function removerMaquina(id) {
    const maquinas = carregarDados();
    const indice = maquinas.findIndex((m) => m.id === id);

    if (indice === -1) {
        console.warn(`[AVISO] Nenhuma maquina encontrada com o ID ${id}. Nada a ser removido`)  
        return false;
    }
    // Remove 1 item a partir do índice encontrado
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