-- =====================================================================
-- SIG-Log Customer (Squad 06) - Políticas de acesso (Row Level Security)
-- STATUS: RASCUNHO [Proposta da equipe] - NÃO TESTADO. Revisar com o grupo.
-- Executar DEPOIS do schema.sql (que já liga o RLS nas tabelas).
--
-- Premissas desta proposta (a validar com Lucas e Joao):
--   1. O login usa o Supabase Auth (tabela auth.users).
--   2. Cada cliente do sistema se liga a um usuário do Auth pela coluna
--      cliente.auth_user_id.
--   3. Atendentes/admins são usuários do Auth com app_metadata.role igual a
--      'ATENDENTE' ou 'ADMIN' (definido pelo painel do Supabase; o usuário
--      comum NÃO consegue alterar app_metadata).
--   4. Status de pedido, valores da cotação e dados de satisfação são
--      gravados pelo backend com a chave service_role (que ignora o RLS).
-- Quem NÃO está logado (anon) continua sem acesso a nada.
-- =====================================================================

-- 1) Ligação entre cliente e usuário autenticado
ALTER TABLE cliente
    ADD COLUMN IF NOT EXISTS auth_user_id uuid UNIQUE REFERENCES auth.users(id) ON DELETE SET NULL;

-- 2) Funções auxiliares (em schema privado, fora da API pública)
CREATE SCHEMA IF NOT EXISTS private;
GRANT USAGE ON SCHEMA private TO authenticated;

-- id do cliente do usuário logado (SECURITY DEFINER evita recursão de RLS)
CREATE OR REPLACE FUNCTION private.meu_cliente_id()
RETURNS uuid
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = public
AS $$
    SELECT id FROM public.cliente WHERE auth_user_id = auth.uid()
$$;

-- true se o usuário logado é atendente ou admin
CREATE OR REPLACE FUNCTION private.eh_atendente()
RETURNS boolean
LANGUAGE sql STABLE
AS $$
    SELECT coalesce(auth.jwt() -> 'app_metadata' ->> 'role', '') IN ('ATENDENTE', 'ADMIN')
$$;

REVOKE ALL ON FUNCTION private.meu_cliente_id() FROM PUBLIC;
REVOKE ALL ON FUNCTION private.eh_atendente()   FROM PUBLIC;
GRANT EXECUTE ON FUNCTION private.meu_cliente_id() TO authenticated;
GRANT EXECUTE ON FUNCTION private.eh_atendente()   TO authenticated;

-- ---------------------------------------------------------------------
-- cliente: vê e altera só o próprio cadastro; atendente vê todos
-- ---------------------------------------------------------------------
DROP POLICY IF EXISTS cliente_select ON cliente;
CREATE POLICY cliente_select ON cliente FOR SELECT TO authenticated
    USING (auth_user_id = (SELECT auth.uid()) OR (SELECT private.eh_atendente()));

DROP POLICY IF EXISTS cliente_insert ON cliente;
CREATE POLICY cliente_insert ON cliente FOR INSERT TO authenticated
    WITH CHECK (auth_user_id = (SELECT auth.uid()));

DROP POLICY IF EXISTS cliente_update ON cliente;
CREATE POLICY cliente_update ON cliente FOR UPDATE TO authenticated
    USING (auth_user_id = (SELECT auth.uid()))
    WITH CHECK (auth_user_id = (SELECT auth.uid()));

-- ---------------------------------------------------------------------
-- cotacao: cliente vê e cria as próprias; atendente vê todas
-- ---------------------------------------------------------------------
DROP POLICY IF EXISTS cotacao_select ON cotacao;
CREATE POLICY cotacao_select ON cotacao FOR SELECT TO authenticated
    USING (cliente_id = (SELECT private.meu_cliente_id()) OR (SELECT private.eh_atendente()));

DROP POLICY IF EXISTS cotacao_insert ON cotacao;
CREATE POLICY cotacao_insert ON cotacao FOR INSERT TO authenticated
    WITH CHECK (cliente_id = (SELECT private.meu_cliente_id()));

-- ---------------------------------------------------------------------
-- pedido: cliente vê e cria os próprios; atendente vê todos
-- (mudança de status: backend com service_role)
-- ---------------------------------------------------------------------
DROP POLICY IF EXISTS pedido_select ON pedido;
CREATE POLICY pedido_select ON pedido FOR SELECT TO authenticated
    USING (cliente_id = (SELECT private.meu_cliente_id()) OR (SELECT private.eh_atendente()));

DROP POLICY IF EXISTS pedido_insert ON pedido;
CREATE POLICY pedido_insert ON pedido FOR INSERT TO authenticated
    WITH CHECK (
        cliente_id = (SELECT private.meu_cliente_id())
        AND (
            cotacao_id IS NULL
            OR EXISTS (
                SELECT 1 FROM cotacao c
                WHERE c.id = cotacao_id AND c.cliente_id = (SELECT private.meu_cliente_id())
            )
        )
    );

-- ---------------------------------------------------------------------
-- ticket: cliente vê e abre os próprios; atendente vê e atualiza todos
-- ---------------------------------------------------------------------
DROP POLICY IF EXISTS ticket_select ON ticket;
CREATE POLICY ticket_select ON ticket FOR SELECT TO authenticated
    USING (cliente_id = (SELECT private.meu_cliente_id()) OR (SELECT private.eh_atendente()));

DROP POLICY IF EXISTS ticket_insert ON ticket;
CREATE POLICY ticket_insert ON ticket FOR INSERT TO authenticated
    WITH CHECK (
        cliente_id = (SELECT private.meu_cliente_id())
        AND (
            pedido_id IS NULL
            OR EXISTS (
                SELECT 1 FROM pedido p
                WHERE p.id = pedido_id AND p.cliente_id = (SELECT private.meu_cliente_id())
            )
        )
    );

DROP POLICY IF EXISTS ticket_update ON ticket;
CREATE POLICY ticket_update ON ticket FOR UPDATE TO authenticated
    USING ((SELECT private.eh_atendente()))
    WITH CHECK ((SELECT private.eh_atendente()));

-- ---------------------------------------------------------------------
-- atendimento: quem enxerga o ticket enxerga as interações dele
-- ---------------------------------------------------------------------
DROP POLICY IF EXISTS atendimento_select ON atendimento;
CREATE POLICY atendimento_select ON atendimento FOR SELECT TO authenticated
    USING (EXISTS (SELECT 1 FROM ticket t WHERE t.id = ticket_id));

DROP POLICY IF EXISTS atendimento_insert ON atendimento;
CREATE POLICY atendimento_insert ON atendimento FOR INSERT TO authenticated
    WITH CHECK (
        EXISTS (SELECT 1 FROM ticket t WHERE t.id = ticket_id)
        AND (
            (autor_tipo = 'ATENDENTE' AND (SELECT private.eh_atendente()))
            OR (autor_tipo = 'CLIENTE' AND NOT (SELECT private.eh_atendente()))
        )
    );

-- ---------------------------------------------------------------------
-- sinistro: cliente vê e registra os próprios (de pedidos dele);
-- atendente vê e atualiza todos
-- ---------------------------------------------------------------------
DROP POLICY IF EXISTS sinistro_select ON sinistro;
CREATE POLICY sinistro_select ON sinistro FOR SELECT TO authenticated
    USING (cliente_id = (SELECT private.meu_cliente_id()) OR (SELECT private.eh_atendente()));

DROP POLICY IF EXISTS sinistro_insert ON sinistro;
CREATE POLICY sinistro_insert ON sinistro FOR INSERT TO authenticated
    WITH CHECK (
        cliente_id = (SELECT private.meu_cliente_id())
        AND EXISTS (
            SELECT 1 FROM pedido p
            WHERE p.id = pedido_id AND p.cliente_id = (SELECT private.meu_cliente_id())
        )
    );

DROP POLICY IF EXISTS sinistro_update ON sinistro;
CREATE POLICY sinistro_update ON sinistro FOR UPDATE TO authenticated
    USING ((SELECT private.eh_atendente()))
    WITH CHECK ((SELECT private.eh_atendente()));

-- ---------------------------------------------------------------------
-- avaliacao: cliente vê e cria as próprias (de pedido/ticket dele);
-- atendente vê todas
-- ---------------------------------------------------------------------
DROP POLICY IF EXISTS avaliacao_select ON avaliacao;
CREATE POLICY avaliacao_select ON avaliacao FOR SELECT TO authenticated
    USING (cliente_id = (SELECT private.meu_cliente_id()) OR (SELECT private.eh_atendente()));

DROP POLICY IF EXISTS avaliacao_insert ON avaliacao;
CREATE POLICY avaliacao_insert ON avaliacao FOR INSERT TO authenticated
    WITH CHECK (
        cliente_id = (SELECT private.meu_cliente_id())
        AND (
            (tipo = 'ENTREGA' AND EXISTS (
                SELECT 1 FROM pedido p
                WHERE p.id = pedido_id AND p.cliente_id = (SELECT private.meu_cliente_id())))
            OR
            (tipo = 'ATENDIMENTO' AND EXISTS (
                SELECT 1 FROM ticket t
                WHERE t.id = ticket_id AND t.cliente_id = (SELECT private.meu_cliente_id())))
        )
    );

-- ---------------------------------------------------------------------
-- satisfacao: só leitura para cliente (os próprios) e atendente;
-- a gravação é feita pelo backend (service_role)
-- ---------------------------------------------------------------------
DROP POLICY IF EXISTS satisfacao_select ON satisfacao;
CREATE POLICY satisfacao_select ON satisfacao FOR SELECT TO authenticated
    USING (cliente_id = (SELECT private.meu_cliente_id()) OR (SELECT private.eh_atendente()));

-- ---------------------------------------------------------------------
-- Permissões nas tabelas (GRANT)
-- O RLS só filtra linhas; antes disso o PostgreSQL exige que o papel tenha
-- permissão na tabela. Sem estes GRANTs, o usuário logado recebe
-- "permission denied for table ...". Só o papel 'authenticated' recebe
-- permissão, e apenas nas operações que as políticas acima permitem.
-- O papel 'anon' (não logado) continua sem nenhuma permissão.
-- ---------------------------------------------------------------------
GRANT USAGE ON SCHEMA public TO authenticated;

GRANT SELECT, INSERT, UPDATE ON cliente     TO authenticated;
GRANT SELECT, INSERT         ON cotacao     TO authenticated;
GRANT SELECT, INSERT         ON pedido      TO authenticated;
GRANT SELECT, INSERT, UPDATE ON ticket      TO authenticated;
GRANT SELECT, INSERT         ON atendimento TO authenticated;
GRANT SELECT, INSERT, UPDATE ON sinistro    TO authenticated;
GRANT SELECT, INSERT         ON avaliacao   TO authenticated;
GRANT SELECT                 ON satisfacao  TO authenticated;

-- ---------------------------------------------------------------------
-- LIMITAÇÕES CONHECIDAS desta proposta:
--  * O cliente pode, ao inserir, preencher colunas que deveriam ser do
--    sistema (ex.: status, valor_estimado). Em versão final, a criação
--    deve passar pelo backend ou usar restrições por coluna.
--  * cliente_update permite ao cliente alterar qualquer coluna do próprio
--    cadastro (inclusive status).
-- ---------------------------------------------------------------------
