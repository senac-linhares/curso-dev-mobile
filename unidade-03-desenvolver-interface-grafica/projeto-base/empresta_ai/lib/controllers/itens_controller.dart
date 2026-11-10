import 'package:flutter/foundation.dart';

import '../dados/itens_exemplo.dart';
import '../models/item.dart';

/// Camada Controller dos itens: busca, pedir e devolver.
/// Quando algo muda, chama notifyListeners() e as telas se redesenham.
class ItensController extends ChangeNotifier {
  // Lista "mestre" com todos os itens disponíveis para empréstimo.
  // É privada (começa com _) para que só o controller possa alterá-la.
  final List<Item> _itens = itensDeExemplo();

  // Lista dos itens que o usuário já pediu (está com eles emprestado).
  final List<Item> _meusPedidos = [];

  // Texto digitado na busca. Começa vazio (sem filtro nenhum).
  String _busca = '';

  // Getter que a tela usa para exibir os itens (ex: controller.itens).
  List<Item> get itens {
    // Se não há texto de busca, devolve todos os itens.
    // List.unmodifiable evita que a tela altere a lista por fora do controller.
    if (_busca.isEmpty) return List.unmodifiable(_itens);

    // Deixa o termo buscado em minúsculas para comparar sem diferenciar
    // maiúsculas/minúsculas (ex: "Bola" e "bola" devem casar).
    final termo = _busca.toLowerCase();

    // Filtra os itens cujo nome OU categoria contenham o termo buscado.
    return _itens
        .where((i) =>
            i.nome.toLowerCase().contains(termo) ||
            i.categoria.toLowerCase().contains(termo))
        .toList();
  }

  // Getter que expõe a lista de pedidos do usuário, também protegida
  // contra alteração externa com List.unmodifiable.
  List<Item> get meusPedidos => List.unmodifiable(_meusPedidos);

  // Atualiza o texto de busca e avisa as telas para se redesenharem
  // (notifyListeners) com a lista já filtrada.
  void buscar(String texto) {
    _busca = texto.trim();
    notifyListeners();
  }

  /// Retorna false se o item já não estava disponível.
  bool pedir(Item item) {
    // Não deixa pedir um item que já está emprestado por outra pessoa.
    if (!item.disponivel) return false;

    // Marca o item como indisponível e adiciona na lista de pedidos do usuário.
    item.disponivel = false;
    _meusPedidos.add(item);

    // Avisa a UI que o estado mudou, para ela se redesenhar.
    notifyListeners();
    return true;
  }

  // Devolve um item: volta a ficar disponível e sai da lista de pedidos.
  void devolver(Item item) {
    item.disponivel = true;
    _meusPedidos.remove(item);
    notifyListeners();
  }
}
