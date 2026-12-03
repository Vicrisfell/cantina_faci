-- Edição cadastral pelo responsável. Escrita somente por RPC (SECURITY DEFINER),
-- sempre restrita ao próprio usuário ou aos próprios dependentes.
-- Requer 20261124120000_responsavel_rls.sql (função is_responsavel_de_aluno).

-- Nome do responsável e telefone (WhatsApp). E-mail e CPF não são editáveis aqui.
create or replace function public.atualizar_dados_responsavel(p_nome text, p_celular text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_celular text := nullif(trim(coalesce(p_celular, '')), '');
begin
  if v_uid is null then
    raise exception 'Sessão expirada. Entre novamente.' using errcode = '42501';
  end if;
  if length(trim(coalesce(p_nome, ''))) < 3 then
    raise exception 'Informe o nome completo.' using errcode = '22023';
  end if;
  if v_celular is not null and v_celular !~ '^[0-9]{10,11}$' then
    raise exception 'Telefone inválido. Informe DDD e número.' using errcode = '22023';
  end if;

  update public.cantina_profiles
     set nome = trim(p_nome)
   where id = v_uid;
  if not found then
    raise exception 'Perfil não encontrado.' using errcode = 'P0002';
  end if;

  update public.membros_organizacao
     set celular = v_celular
   where id_usuario = v_uid;
  if not found then
    insert into public.membros_organizacao (id_usuario, celular)
    values (v_uid, v_celular);
  end if;
end;
$$;

-- Endereço do responsável (membros_organizacao).
create or replace function public.atualizar_endereco_responsavel(
  p_endereco text,
  p_num_end text,
  p_bairro text,
  p_cep text,
  p_cidade text,
  p_estado text,
  p_complemento text
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_complemento text := nullif(trim(coalesce(p_complemento, '')), '');
begin
  if v_uid is null then
    raise exception 'Sessão expirada. Entre novamente.' using errcode = '42501';
  end if;
  if p_cep !~ '^[0-9]{8}$' then
    raise exception 'CEP inválido. Informe 8 dígitos.' using errcode = '22023';
  end if;
  if p_estado !~ '^[A-Z]{2}$' then
    raise exception 'UF inválida. Use a sigla com 2 letras.' using errcode = '22023';
  end if;

  update public.membros_organizacao
     set endereco = trim(p_endereco),
         num_end = trim(p_num_end),
         bairro = trim(p_bairro),
         cep = p_cep,
         cidade = trim(p_cidade),
         estado = p_estado,
         complemento = v_complemento
   where id_usuario = v_uid;
  if not found then
    insert into public.membros_organizacao
      (id_usuario, endereco, num_end, bairro, cep, cidade, estado, complemento)
    values
      (v_uid, trim(p_endereco), trim(p_num_end), trim(p_bairro), p_cep,
       trim(p_cidade), p_estado, v_complemento);
  end if;
end;
$$;

-- Dados do dependente (aluno). Só o responsável vinculado pode alterar.
create or replace function public.atualizar_dependente(
  p_id_aluno uuid,
  p_nome text,
  p_serie text
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if (select auth.uid()) is null then
    raise exception 'Sessão expirada. Entre novamente.' using errcode = '42501';
  end if;
  if not public.is_responsavel_de_aluno(p_id_aluno) then
    raise exception 'Você não é responsável por este aluno.' using errcode = '42501';
  end if;
  if length(trim(coalesce(p_nome, ''))) < 3 then
    raise exception 'Informe o nome completo do aluno.' using errcode = '22023';
  end if;
  if length(trim(coalesce(p_serie, ''))) < 1 then
    raise exception 'Informe a série ou turma.' using errcode = '22023';
  end if;

  update public.aluno
     set nome_completo_aluno = trim(p_nome),
         serie = trim(p_serie)
   where id_aluno = p_id_aluno;
  if not found then
    raise exception 'Aluno não encontrado.' using errcode = 'P0002';
  end if;
end;
$$;

revoke execute on function public.atualizar_dados_responsavel(text, text) from public, anon;
revoke execute on function public.atualizar_endereco_responsavel(text, text, text, text, text, text, text) from public, anon;
revoke execute on function public.atualizar_dependente(uuid, text, text) from public, anon;
grant execute on function public.atualizar_dados_responsavel(text, text) to authenticated;
grant execute on function public.atualizar_endereco_responsavel(text, text, text, text, text, text, text) to authenticated;
grant execute on function public.atualizar_dependente(uuid, text, text) to authenticated;
