const fs = require('fs');

const sensores = [
  { codigo: "S01", tipo: "Temperatura", leituraAtual: 75.2, unidade: "°C", status: "Normal" },
  { codigo: "S02", tipo: "Pressão", leituraAtual: 8.5, unidade: "bar", status: "Alerta" },
  { codigo: "S03", tipo: "Vibração", leituraAtual: 1.2, unidade: "mm/s", status: "Normal" },
];

fs.writeFileSync('sensores.json', JSON.stringify(sensores, null, 5));

console.log("Arquivo monitoramento criado com sucesso");


https://github.com/viniciushr1402-alt/2_TERMO/tree/5ea79edb7ae5d8f2c942f268f2ef51170524505b/PBE1