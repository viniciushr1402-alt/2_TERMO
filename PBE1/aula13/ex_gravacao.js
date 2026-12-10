const fs = require('fs')

console.log("=== SISTEMA DE REGISTRO DE MÁQUINAS ===")

const maquinasIndustriais = [
{id: 167, nome:"Torno Mecanico Universal", setor: "Usinagem", operacional: true},
{id: 168, nome:"Fresadora Ferramenteira", setor: "Usinagem", operacional: true},
{id: 169, nome:"Prensa Hidraulica 50T", setor: "Estamparia", operacional: true}
]
fs.writeFileSync('maquina_industriais.json', JSON.stringify (maquinasIndustriais, null, 2));
console.log("Ficheiro equipamentos.json guardado.");