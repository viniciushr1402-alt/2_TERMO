const fs = require('node:fs');
const path = require("node:path");

const CAMINHO_ARQUIVO = path.join(__dirname, 'maquinas.join');

function carregaDados(){
    try{
        if(!fs.existsSync(CAMINHO_ARQUIVO)){
            console.warn("aviso: 'maquinas.json' não encontrado. Iniciando lista vazia.");
            return[];
        }
        const texto = fs.readFileSync(CAMINHO_ARQUIVO, 'utf-8');
        if(!texto.trim()){
            return[];
        }
        return JSON.parse(texto);
    } catch (erro){
        console.error("Erro critico ao carregar dados:", erro. message);
        return [];
    }
}

const dados = carregarDados();
console.log("Maquinas carrgadas com sucesso:", dados.length);

module.exports =  {
    carregaDados
}

