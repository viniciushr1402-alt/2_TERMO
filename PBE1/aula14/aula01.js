// Importa os modulos do Node pra ler arquivos e montar caminhos de pastas
const fs = require('node:fs');
const path = require("node:path");

// Define o caminho completo ate o arquivo de dados
const CAMINHO_ARQUIVO = path.join(__dirname, 'maquinas.join');

function carregaDados() {
    try {
        // Verifica se o arquivo existe antes de abrir, se nao existir devolve lista vazia
        if (!fs.existsSync(CAMINHO_ARQUIVO)) {
            console.warn("aviso: 'maquinas.json' não encontrado. Iniciando lista vazia.");
            return [];
        }

        // Le o conteudo como texto e devolve vazio se tiver em branco
        const texto = fs.readFileSync(CAMINHO_ARQUIVO, 'utf-8');
        if (!texto.trim()) {
            return [];
        }

        // Converte o texto do arquivo pra array/objeto JavaScript
        return JSON.parse(texto);
    } catch (erro) {
        // Segura qualquer falha inesperada (tipo JSON quebrado) pro programa nao travar
        console.error("Erro critico ao carregar dados:", erro.message);
        return [];
    }
}

// Chama a funcao e mostra o total carregado
const dados = carregaDados();
console.log("Maquinas carrgadas com sucesso:", dados.length);

// Exporta a funcao pra ser usada em outros arquivos do projeto
module.exports = {
    carregaDados
}




/*
COMANDOS- PROFESSOR ESSA PARTE FOI FEITA NA IA!!! DECIDIMOS FAZER ISSO POIS COMO E PARA EXPLICAR OS COMANDOS USADOS NAO FALAMOS TODOS ATE DO MAIS BASICOS, ENTAO LISTAMOS TODOS QUE USAMOS E CRIAMOS UM PEQUENO TRECHO EXPLICANDO, ALEM de colocarmos o obs em todos.


  - require('node:fs') / require('node:path'): Puxam as ferramentas nativas do Node pra mexer com arquivos e montar caminhos de pastas.
  - path.join(__dirname, ...): Junta a pasta atual do script com o nome do arquivo sem dar erro de barra no Windows ou Linux.
  - fs.existsSync(): Checa se o arquivo existe mesmo antes de tentar abrir (devolve true ou false).
  - fs.readFileSync(): Le o arquivo inteiro de uma vez e traz o conteudo como texto.
  - .trim(): Tira os espacos em branco e linhas vazias das pontas do texto pra ver se o arquivo nao ta vazio.
  - JSON.parse(): Transforma o texto puro do JSON em uma lista/objeto de verdade pro JavaScript conseguir usar.
  - try / catch: Tenta rodar o codigo; se der algum erro (tipo JSON quebrado), o catch segura a bronca sem travar o programa.
  - module.exports: Deixa a funcao disponivel pra ser puxada em outros arquivos com require().

  Obs: Se bater aquela duvida do que algum comando faz nos proximos arquivos, e so voltar aqui no aula01 pra relembrar!
*/