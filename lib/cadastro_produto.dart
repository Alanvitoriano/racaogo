import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CadastroProduto extends StatefulWidget {
  final String uid;

  const CadastroProduto({super.key, required this.uid});

  @override
  State<CadastroProduto> createState() => _CadastroProdutoState();
}

class _CadastroProdutoState extends State<CadastroProduto> {
  final marca = TextEditingController();
  final preco = TextEditingController();
  final estoque = TextEditingController();
  final unidade = TextEditingController(); // ✅ agora é texto livre
  final sabor = TextEditingController();
  final animalEspecifico = TextEditingController();

  bool loading = false;

  final List<String> especies = [
    "Selecione o tipo de pet",
    "Cães (Pets domésticos)",
    "Gatos (Pets domésticos)",
    "Aves (Pássaros)",
    "Peixes (Aquáticos)",
    "Répteis (Exóticos)",
    "Roedores (Pequenos pets)",
    "Animais de Fazenda",
    "Todos os pets",
  ];

  final List<String> tipos = [
    "Selecione o tipo de produto",
    "Ração",
    "Alimentação úmida",
    "Petiscos",
    "Medicamentos",
    "Higiene e Cuidados",
    "Brinquedos",
    "Acessórios",
  ];

  String tipo = "Selecione o tipo de produto";
  String especie = "Selecione o tipo de pet";

  Future upload() async {
    if (marca.text.isEmpty ||
        preco.text.isEmpty ||
        estoque.text.isEmpty ||
        unidade.text.isEmpty ||
        tipo == "Selecione o tipo de produto" ||
        especie == "Selecione o tipo de pet") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Preencha os campos obrigatórios")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      await FirebaseFirestore.instance.collection('produtos').add({
        'marca': marca.text,
        'preco': double.tryParse(preco.text.replaceAll(',', '.')) ?? 0,
        'estoque': int.tryParse(estoque.text) ?? 0,

        // 📦 agora livre: ex "15kg", "300g"
        'quantidadeUnidade': unidade.text,

        'tipo': tipo,
        'especie': especie,

        // opcionais
        'sabor': sabor.text,
        'animalEspecifico': animalEspecifico.text,

        'createdAt': DateTime.now(),
        'lojaId': widget.uid,
      });

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Erro: $e")));
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),

      appBar: AppBar(
        backgroundColor: Colors.orange,
        title: const Text("Cadastrar Produto"),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: marca, decoration: input("Marca *")),
            const SizedBox(height: 12),

            TextField(
              controller: preco,
              decoration: input("Preço *"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),

            TextField(
              controller: estoque,
              decoration: input("Estoque *"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),

            // 📦 unidade livre
            TextField(
              controller: unidade,
              decoration: input("Quantidade (ex: 15kg / 300g) *"),
            ),
            const SizedBox(height: 12),

            TextField(controller: sabor, decoration: input("Sabor (opcional)")),
            const SizedBox(height: 12),

            TextField(
              controller: animalEspecifico,
              decoration: input("Animal específico (opcional)"),
            ),

            const SizedBox(height: 15),

            dropdown("Tipo de Produto", tipo, tipos, (value) {
              setState(() => tipo = value ?? tipo);
            }),

            const SizedBox(height: 15),

            dropdown("Animal", especie, especies, (value) {
              setState(() => especie = value ?? especie);
            }),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: loading ? null : upload,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("SALVAR PRODUTO"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration input(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget dropdown(
    String label,
    String value,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: DropdownButton(
        value: items.contains(value) ? value : items.first,
        isExpanded: true,
        underline: const SizedBox(),
        items: items
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}
