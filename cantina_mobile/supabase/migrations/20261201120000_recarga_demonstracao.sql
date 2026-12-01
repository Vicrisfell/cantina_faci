-- Recarga de demonstração (ambiente de apresentação acadêmica, não produção).
-- O responsável só consegue creditar a carteira dos PRÓPRIOS filhos, com teto por operação.
-- Requer a migration 20261124120000_responsavel_rls.sql (função is_responsavel_de_aluno).

create or replace function public.recarga_demonstracao(p_id_aluno uuid, p_valor numeric)
returns numeric
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_carteira public.carteira%rowtype;
  v_novo_saldo numeric;
begin
  if (select auth.uid()) is null then
    raise exception 'Sessão expirada. Entre novamente.' using errcode = '42501';
  end if;

  if not public.is_responsavel_de_aluno(p_id_aluno) then
    raise exception 'Você não é responsável por este aluno.' using errcode = '42501';
  end if;

  if p_valor is null or p_valor <= 0 or p_valor > 50 then
    raise exception 'Valor de recarga inválido. Permitido: entre R$ 0,01 e R$ 50,00.'
      using errcode = '22023';
  end if;

  select * into v_carteira
  from public.carteira
  where id_aluno = p_id_aluno
  order by criado_em
  limit 1
  for update;

  if not found then
    raise exception 'Este aluno não tem carteira cadastrada.' using errcode = 'P0002';
  end if;

  update public.carteira
     set saldo = saldo + p_valor
   where id_carteira = v_carteira.id_carteira
  returning saldo into v_novo_saldo;

  insert into public.movimentacao_carteira (id_carteira, id_unid, tipo, valor)
  values (v_carteira.id_carteira, v_carteira.id_unid, 'credito', p_valor);

  return v_novo_saldo;
end;
$$;

revoke execute on function public.recarga_demonstracao(uuid, numeric) from public, anon;
grant execute on function public.recarga_demonstracao(uuid, numeric) to authenticated;
