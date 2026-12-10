const fs = require('fs');
const readline = require('readline-sync');

console.log("=== CADASTRO DE FERRAMENTAL ===");
const qtde = entradaquestionInt("Qual a quantidade de peças a serem cadastradas:")

const  ferramentas = []

for (let i = 0; i < qtde; i++) {
console.log(`Item ${i + 1} de ${qtde}:`);
const nome = entrada.question("Nome da ferramenta: ");
const quantidade = entrada.questionInt(" Insira a Quantidade: ");
const custoUnitario = entrada.questionFloat("Custo unitario : ");

listaFerramentas.push({nome: nome,
quantidade: quantidade,
custoUnitario: custoUnitario
});
}
fs.writeFileSync('ferramentas.json', JSON.stringify(listaFerramentas, null, 2));
 
console.log(`Sucesso: ${ferramentas.length} itens gravados em 'ferramentas.json'.`);