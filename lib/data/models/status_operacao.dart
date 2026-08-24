enum StatusOperacao { concluida, emAndamento, pendente, cancelada }

abstract final class StatusOperacaoApi {
  static StatusOperacao fromValue(String? value) {
    return switch (value) {
      'concluida' => StatusOperacao.concluida,
      'em_andamento' => StatusOperacao.emAndamento,
      'cancelada' => StatusOperacao.cancelada,
      _ => StatusOperacao.pendente,
    };
  }
}
