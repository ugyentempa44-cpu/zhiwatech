update public.profiles set role='admin',is_active=true,updated_at=now() where id=(select id from auth.users where lower(email)=lower('ugyentempa44@gmail.com'));
select u.email,p.role,p.is_active from auth.users u join public.profiles p on p.id=u.id where lower(u.email)=lower('ugyentempa44@gmail.com');
