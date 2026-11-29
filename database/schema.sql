-- =====================================================================
-- SIG-Log Customer (Squad 06) - Estrutura do banco de dados
-- SGBD: PostgreSQL (hospedado no Supabase)
-- STATUS: RASCUNHO [Proposta da equipe] - revisar antes de executar.
-- Campos e valores permitidos são sugestões; a lista de tabelas vem do
-- material do projeto. Veja docs/09_database.md.
-- ATENÇÃO: este arquivo NÃO deve conter senhas, tokens ou chaves.
-- =====================================================================

-- Função para atualizar automaticamente a coluna atualizado_em
CREATE OR REPLACE FUNCTION set_atualizado_em()
RETURNS trigger AS $$
BEGIN
    NEW.atualizado_em = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ---------------------------------------------------------------------
-- cliente
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS cliente (
    id             uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    tipo_pessoa    text NOT NULL CHECK (tipo_pessoa IN ('PF', 'PJ')),
    nome           text NOT NULL,
    documento      text NOT NULL UNIQUE,   -- CPF ou CNPJ (dado sensível)
    email          text NOT NULL UNIQUE,
    telefone       text,
    cep            text,
    logradouro     text,
    numero         text,
    complemento    text,
    bairro         text,
    cidade         text,
    uf             char(2),
    status         text NOT NULL DEFAULT 'ATIVO' CHECK (status IN ('ATIVO', 'INATIVO')),
    criado_em      timestamptz NOT NULL DEFAULT now(),
    atualizado_em  timestamptz NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------
-- cotacao
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS cotacao (
    id                   uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    cliente_id           uuid NOT NULL REFERENCES cliente(id),
    origem_cidade        text NOT NULL,
    origem_uf            char(2) NOT NULL,
    origem_cep           text,
    destino_cidade       text NOT NULL,
    destino_uf           char(2) NOT NULL,
    destino_cep          text,
    descricao_carga      text NOT NULL,
    peso_kg              numeric(12,2) NOT NULL CHECK (peso_kg > 0),
    volume_m3            numeric(12,3) CHECK (volume_m3 IS NULL OR volume_m3 > 0),
    valor_declarado      numeric(14,2) CHECK (valor_declarado IS NULL OR valor_declarado >= 0),
    valor_estimado       numeric(14,2),
    prazo_estimado_dias  integer,
    status               text NOT NULL DEFAULT 'SOLICITADA'
                         CHECK (status IN ('SOLICITADA', 'RESPONDIDA', 'ACEITA', 'RECUSADA', 'EXPIRADA')),
    validade_ate         timestamptz,
    criado_em            timestamptz NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------
-- pedido
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS pedido (
    id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    numero           bigint GENERATED ALWAYS AS IDENTITY (START WITH 1001) UNIQUE,
    cliente_id       uuid NOT NULL REFERENCES cliente(id),
    cotacao_id       uuid REFERENCES cotacao(id),
    origem_cidade    text NOT NULL,
    origem_uf        char(2) NOT NULL,
    origem_cep       text,
    destino_cidade   text NOT NULL,
    destino_uf       char(2) NOT NULL,
    destino_cep      text,
    descricao_carga  text NOT NULL,
    peso_kg          numeric(12,2) NOT NULL CHECK (peso_kg > 0),
    volume_m3        numeric(12,3) CHECK (volume_m3 IS NULL OR volume_m3 > 0),
    valor_declarado  numeric(14,2) CHECK (valor_declarado IS NULL OR valor_declarado >= 0),
    status           text NOT NULL DEFAULT 'CRIADO'
                     CHECK (status IN ('CRIADO', 'EM_SEPARACAO', 'EM_TRANSITO', 'ENTREGUE', 'CANCELADO')),
    criado_em        timestamptz NOT NULL DEFAULT now(),
    atualizado_em    timestamptz NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------
-- ticket
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS ticket (
    id             uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    cliente_id     uuid NOT NULL REFERENCES cliente(id),
    pedido_id      uuid REFERENCES pedido(id),
    categoria      text NOT NULL DEFAULT 'DUVIDA'
                   CHECK (categoria IN ('DUVIDA', 'RECLAMACAO', 'SOLICITACAO', 'OUTRO')),
    prioridade     text NOT NULL DEFAULT 'MEDIA' CHECK (prioridade IN ('BAIXA', 'MEDIA', 'ALTA')),
    assunto        text NOT NULL,
    descricao      text,
    status         text NOT NULL DEFAULT 'ABERTO'
                   CHECK (status IN ('ABERTO', 'EM_ATENDIMENTO', 'AGUARDANDO_CLIENTE', 'RESOLVIDO', 'FECHADO')),
    sla_limite     timestamptz,
    criado_em      timestamptz NOT NULL DEFAULT now(),
    atualizado_em  timestamptz NOT NULL DEFAULT now(),
    fechado_em     timestamptz
);

-- ---------------------------------------------------------------------
-- atendimento
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS atendimento (
    id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    ticket_id   uuid NOT NULL REFERENCES ticket(id) ON DELETE CASCADE,
    autor_tipo  text NOT NULL CHECK (autor_tipo IN ('CLIENTE', 'ATENDENTE', 'SISTEMA')),
    autor_ref   text,
    canal       text NOT NULL DEFAULT 'PORTAL' CHECK (canal IN ('PORTAL', 'EMAIL', 'TELEFONE')),
    mensagem    text NOT NULL,
    criado_em   timestamptz NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------
-- sinistro
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS sinistro (
    id                       uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    pedido_id                uuid NOT NULL REFERENCES pedido(id),
    cliente_id               uuid NOT NULL REFERENCES cliente(id),
    tipo                     text NOT NULL CHECK (tipo IN ('AVARIA', 'EXTRAVIO', 'FALTA', 'OUTRO')),
    descricao                text NOT NULL,
    valor_estimado_prejuizo  numeric(14,2) CHECK (valor_estimado_prejuizo IS NULL OR valor_estimado_prejuizo >= 0),
    status                   text NOT NULL DEFAULT 'REGISTRADO'
                             CHECK (status IN ('REGISTRADO', 'EM_ANALISE', 'APROVADO', 'NEGADO', 'INDENIZADO')),
    criado_em                timestamptz NOT NULL DEFAULT now(),
    atualizado_em            timestamptz NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------
-- avaliacao
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS avaliacao (
    id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    cliente_id  uuid NOT NULL REFERENCES cliente(id),
    tipo        text NOT NULL CHECK (tipo IN ('ATENDIMENTO', 'ENTREGA')),
    ticket_id   uuid REFERENCES ticket(id),
    pedido_id   uuid REFERENCES pedido(id),
    nota        smallint NOT NULL CHECK (nota BETWEEN 1 AND 5),
    comentario  text,
    criado_em   timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT avaliacao_referencia_ck CHECK (
        (tipo = 'ATENDIMENTO' AND ticket_id IS NOT NULL) OR
        (tipo = 'ENTREGA'     AND pedido_id IS NOT NULL)
    )
);

-- ---------------------------------------------------------------------
-- satisfacao
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS satisfacao (
    id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    cliente_id    uuid NOT NULL REFERENCES cliente(id),
    avaliacao_id  uuid UNIQUE REFERENCES avaliacao(id),
    indicador     text NOT NULL CHECK (indicador IN ('CSAT', 'NPS')),
    pontuacao     smallint NOT NULL,
    classificacao text NOT NULL CHECK (classificacao IN ('SATISFEITO', 'NEUTRO', 'INSATISFEITO')),
    criado_em     timestamptz NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------
-- Índices
-- ---------------------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_cotacao_cliente    ON cotacao(cliente_id);
CREATE INDEX IF NOT EXISTS idx_pedido_cliente     ON pedido(cliente_id);
CREATE INDEX IF NOT EXISTS idx_pedido_status      ON pedido(status);
CREATE INDEX IF NOT EXISTS idx_ticket_cliente     ON ticket(cliente_id);
CREATE INDEX IF NOT EXISTS idx_ticket_status      ON ticket(status);
CREATE INDEX IF NOT EXISTS idx_atendimento_ticket ON atendimento(ticket_id);
CREATE INDEX IF NOT EXISTS idx_sinistro_pedido    ON sinistro(pedido_id);
CREATE INDEX IF NOT EXISTS idx_sinistro_cliente   ON sinistro(cliente_id);
CREATE INDEX IF NOT EXISTS idx_avaliacao_cliente  ON avaliacao(cliente_id);

-- ---------------------------------------------------------------------
-- Triggers de atualizado_em
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_cliente_atualizado  ON cliente;
CREATE TRIGGER trg_cliente_atualizado  BEFORE UPDATE ON cliente
    FOR EACH ROW EXECUTE FUNCTION set_atualizado_em();

DROP TRIGGER IF EXISTS trg_pedido_atualizado   ON pedido;
CREATE TRIGGER trg_pedido_atualizado   BEFORE UPDATE ON pedido
    FOR EACH ROW EXECUTE FUNCTION set_atualizado_em();

DROP TRIGGER IF EXISTS trg_ticket_atualizado   ON ticket;
CREATE TRIGGER trg_ticket_atualizado   BEFORE UPDATE ON ticket
    FOR EACH ROW EXECUTE FUNCTION set_atualizado_em();

DROP TRIGGER IF EXISTS trg_sinistro_atualizado ON sinistro;
CREATE TRIGGER trg_sinistro_atualizado BEFORE UPDATE ON sinistro
    FOR EACH ROW EXECUTE FUNCTION set_atualizado_em();

-- ---------------------------------------------------------------------
-- Segurança: Row Level Security (RLS)  [Proposta]
-- A API de dados do Supabase expõe as tabelas do schema public.
-- Com o RLS ligado e SEM políticas, a chave pública (anon) não lê nem
-- grava nada. O SQL Editor e a chave service_role continuam com acesso.
-- As políticas de acesso (quem vê o quê) ainda precisam ser definidas
-- pela equipe, conforme a forma de autenticação escolhida.
-- Veja docs/11_security.md.
-- ---------------------------------------------------------------------
ALTER TABLE cliente      ENABLE ROW LEVEL SECURITY;
ALTER TABLE cotacao      ENABLE ROW LEVEL SECURITY;
ALTER TABLE pedido       ENABLE ROW LEVEL SECURITY;
ALTER TABLE ticket       ENABLE ROW LEVEL SECURITY;
ALTER TABLE atendimento  ENABLE ROW LEVEL SECURITY;
ALTER TABLE sinistro     ENABLE ROW LEVEL SECURITY;
ALTER TABLE avaliacao    ENABLE ROW LEVEL SECURITY;
ALTER TABLE satisfacao   ENABLE ROW LEVEL SECURITY;

-- Exemplo de política (COMENTADO, só para ilustrar; exige uma coluna que
-- ligue o cliente ao usuário autenticado, que ainda não existe no modelo):
-- CREATE POLICY "cliente le os proprios pedidos" ON pedido
--     FOR SELECT TO authenticated
--     USING (cliente_id IN (SELECT id FROM cliente WHERE auth_user_id = auth.uid()));
