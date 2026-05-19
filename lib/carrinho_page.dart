import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CarrinhoPage extends StatefulWidget {
  final List carrinho;
  final double total;

  final String enderecoLoja;
  final String telefoneLoja;

  const CarrinhoPage({
    super.key,
    required this.carrinho,
    required this.total,
    required this.enderecoLoja,
    required this.telefoneLoja,
  });

  @override
  State<CarrinhoPage> createState() => _CarrinhoPageState();
}

class _CarrinhoPageState extends State<CarrinhoPage> {
  String pagamento = "retirada";

  final endereco = TextEditingController();
  final cep = TextEditingController();
  final telefone = TextEditingController();

  bool salvarEndereco = false;

  double get totalAtualizado {
    double total = 0;

    for (var item in widget.carrinho) {
      total += item.preco * item.quantidade;
    }

    return total;
  }

  Future finalizarPedido() async {
    // 🚚 valida entrega
    if (pagamento == "entrega") {
      if (cep.text.isEmpty || endereco.text.isEmpty || telefone.text.isEmpty) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("Campos obrigatórios"),
            content: const Text("Preencha CEP, endereço e telefone."),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              ),
            ],
          ),
        );

        return;
      }
    }

    // ⚠️ confirmar compra
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Finalizar pedido"),
        content: const Text("Tem certeza que deseja finalizar a compra?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancelar"),
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Confirmar"),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    // ✅ salvar pedido
    await FirebaseFirestore.instance.collection('pedidos').add({
      'pagamento': pagamento,

      'cep': cep.text,
      'endereco': endereco.text,
      'telefone': telefone.text,

      'total': totalAtualizado,

      'produtos': widget.carrinho
          .map(
            (e) => {
              'nome': e.nome,
              'preco': e.preco,
              'quantidade': e.quantidade,
            },
          )
          .toList(),

      'createdAt': DateTime.now(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Pedido realizado com sucesso")),
    );

    setState(() {
      widget.carrinho.clear();
    });

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          backgroundColor: Colors.orange,
          title: const Text("Carrinho"),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),

            child: Column(
              children: [
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: widget.carrinho.length,
                  itemBuilder: (context, index) {
                    final item = widget.carrinho[index];

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.shopping_bag,
                              color: Colors.orange,
                              size: 32,
                            ),

                            const SizedBox(width: 10),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.nome,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  const SizedBox(height: 4),

                                  Text(
                                    "R\$ ${(item.preco * item.quantidade).toStringAsFixed(2)}",
                                  ),
                                ],
                              ),
                            ),

                            IconButton(
                              onPressed: () {
                                setState(() {
                                  if (item.quantidade > 1) {
                                    item.quantidade--;
                                  } else {
                                    widget.carrinho.removeAt(index);
                                  }
                                });
                              },
                              icon: const Icon(Icons.remove_circle),
                              color: Colors.red,
                            ),

                            Text(
                              item.quantidade.toString(),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),

                            IconButton(
                              onPressed: () {
                                setState(() {
                                  item.quantidade++;
                                });
                              },
                              icon: const Icon(Icons.add_circle),
                              color: Colors.green,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(blurRadius: 5, color: Colors.black12),
                    ],
                  ),

                  child: Column(
                    children: [
                      Text(
                        "Total: R\$ ${totalAtualizado.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),

                      const SizedBox(height: 20),

                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Forma de pagamento",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      RadioListTile(
                        title: const Text("Pagar na retirada"),
                        value: "retirada",
                        groupValue: pagamento,
                        onChanged: (value) {
                          setState(() {
                            pagamento = value.toString();
                          });
                        },
                      ),

                      if (pagamento == "retirada")
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Retirar na loja",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text("📍 ${widget.enderecoLoja}"),
                              Text("📞 ${widget.telefoneLoja}"),
                            ],
                          ),
                        ),

                      RadioListTile(
                        title: const Text("Pagar na entrega"),
                        value: "entrega",
                        groupValue: pagamento,
                        onChanged: (value) {
                          setState(() {
                            pagamento = value.toString();
                          });
                        },
                      ),

                      if (pagamento == "entrega")
                        Column(
                          children: [
                            TextField(
                              controller: cep,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: "CEP",
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            TextField(
                              controller: endereco,
                              decoration: InputDecoration(
                                labelText: "Endereço",
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            TextField(
                              controller: telefone,
                              keyboardType: TextInputType.phone,
                              decoration: InputDecoration(
                                labelText: "Telefone para contato",
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),

                            CheckboxListTile(
                              value: salvarEndereco,
                              onChanged: (value) {
                                setState(() {
                                  salvarEndereco = value!;
                                });
                              },
                              title: const Text("Salvar endereço"),
                              controlAffinity: ListTileControlAffinity.leading,
                            ),
                          ],
                        ),

                      const SizedBox(height: 15),

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                          ),
                          onPressed: finalizarPedido,
                          child: const Text(
                            "FINALIZAR PEDIDO",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
