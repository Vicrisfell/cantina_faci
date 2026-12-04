-- Supabase Realtime: publica as tabelas usadas para atualizar o app na hora
-- (operador: carteira, venda, estoque; responsável: carteira, venda,
-- movimentacao_carteira). Idempotente; ignora tabelas inexistentes e
-- projetos sem a publicação `supabase_realtime`.
-- A RLS existente continua valendo: cada usuário só recebe eventos das
-- linhas que já pode ler (operador_rls.sql / responsavel_rls.sql).
do $$
declare
  t text;
begin
  if not exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    raise notice 'Publicação supabase_realtime não encontrada; nada a fazer.';
    return;
  end if;

  foreach t in array array['carteira', 'venda', 'estoque', 'movimentacao_carteira'] loop
    if to_regclass(format('public.%I', t)) is not null
       and not exists (
         select 1 from pg_publication_tables
         where pubname = 'supabase_realtime'
           and schemaname = 'public'
           and tablename = t
       ) then
      execute format('alter publication supabase_realtime add table public.%I', t);
    end if;
  end loop;
end
$$;
