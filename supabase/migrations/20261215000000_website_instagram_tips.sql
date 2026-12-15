begin;

-- Website visitors can see published tips only; all writes go through editor RPCs.
create table growth_internal.website_instagram_tips (
 id uuid primary key default gen_random_uuid(),
 title text not null check (length(btrim(title)) between 1 and 120),
 body text not null check (length(btrim(body)) between 1 and 2000),
 source_url text check (source_url is null or (length(source_url) <= 2048 and source_url ~* '^https://[^[:space:]/?#]+([/?#][^[:space:]]*)?$')),
 published boolean not null default false,
 published_at timestamptz,
 updated_at timestamptz not null default now()
);
alter table growth_internal.website_instagram_tips enable row level security;
revoke all on growth_internal.website_instagram_tips from public, anon, authenticated, service_role;

create function public.website_instagram_tips()
returns table(title text, body text, source_url text, published_at timestamptz)
language sql stable security definer set search_path='' as $$
 select t.title,t.body,t.source_url,t.published_at
 from growth_internal.website_instagram_tips t where t.published
 order by t.published_at desc,t.id desc limit 100
$$;
create function public.admin_website_instagram_tips()
returns table(id uuid,title text,body text,source_url text,published boolean,published_at timestamptz,updated_at timestamptz)
language plpgsql security definer set search_path='' as $$
begin
 perform growth_internal.require_admin();
 return query select t.id,t.title,t.body,t.source_url,t.published,t.published_at,t.updated_at
 from growth_internal.website_instagram_tips t order by t.updated_at desc,t.id desc;
end $$;
create function public.admin_save_website_instagram_tip(p_id uuid,p_title text,p_body text,p_source_url text,p_published boolean)
returns uuid language plpgsql security definer set search_path='' as $$
declare result uuid; clean_url text := nullif(btrim(p_source_url),'');
begin
 perform growth_internal.require_admin_editor();
 if p_published is null or p_title is null or length(btrim(p_title)) not between 1 and 120
    or p_body is null or length(btrim(p_body)) not between 1 and 2000
    or (clean_url is not null and (length(clean_url)>2048 or clean_url !~* '^https://[^[:space:]/?#]+([/?#][^[:space:]]*)?$')) then
  raise exception 'Invalid tip';
 end if;
 if p_id is null then
  insert into growth_internal.website_instagram_tips(title,body,source_url,published,published_at)
  values(btrim(p_title),btrim(p_body),clean_url,p_published,case when p_published then now() end) returning id into result;
 else
  update growth_internal.website_instagram_tips t set title=btrim(p_title),body=btrim(p_body),source_url=clean_url,
   published=p_published,published_at=case when not p_published then null when not t.published then now() else t.published_at end,updated_at=now()
  where t.id=p_id returning t.id into result;
  if not found then raise exception 'Tip not found'; end if;
 end if;
 insert into growth_internal.admin_operations_audit(actor_id,action,subject_id,details)
 values(auth.uid(),'Website Instagram tip saved',result,case when p_published then 'published' else 'draft' end);
 return result;
end $$;
create function public.admin_delete_website_instagram_tip(p_id uuid) returns void
language plpgsql security definer set search_path='' as $$
begin
 perform growth_internal.require_admin_editor();
 delete from growth_internal.website_instagram_tips where id=p_id;
 if not found then raise exception 'Tip not found'; end if;
 insert into growth_internal.admin_operations_audit(actor_id,action,subject_id) values(auth.uid(),'Website Instagram tip deleted',p_id);
end $$;
revoke all on function public.website_instagram_tips(), public.admin_website_instagram_tips(), public.admin_save_website_instagram_tip(uuid,text,text,text,boolean), public.admin_delete_website_instagram_tip(uuid) from public,anon,authenticated;
grant execute on function public.website_instagram_tips() to anon,authenticated;
grant execute on function public.admin_website_instagram_tips(), public.admin_save_website_instagram_tip(uuid,text,text,text,boolean), public.admin_delete_website_instagram_tip(uuid) to authenticated;
commit;
