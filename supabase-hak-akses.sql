-- LAPSTORE - batasan hak akses di sisi database (opsional tapi disarankan)
-- Jalankan SEKALI di Supabase > SQL Editor, SETELAH aplikasi versi hak akses Admin sudah live.
-- Efek: akun yang BUKAN Pemilik tidak bisa menulis/mengubah/menghapus data modal, koreksi kas,
-- snapshot tutup buku, dan isi Sampah, walau memakai API langsung (bukan lewat tampilan aplikasi).
-- Jika email Pemilik berubah, ubah daftar di fungsi is_owner().

create or replace function public.is_owner() returns boolean
language sql stable as $$
  select lower(coalesce(auth.jwt() ->> 'email', '')) in
    ('bambangirawan99@gmail.com', 'ogiiskandar123@gmail.com');
$$;

drop policy if exists "Batasi tulis data sensitif (insert)" on kv_store;
drop policy if exists "Batasi tulis data sensitif (update)" on kv_store;
drop policy if exists "Batasi tulis data sensitif (delete)" on kv_store;

create policy "Batasi tulis data sensitif (insert)" on kv_store as restrictive for insert
  with check (public.is_owner() or not (key like 'modal-entry:%' or key like 'kas-koreksi:%' or key like 'closing:%' or key like 'trash:%'));
create policy "Batasi tulis data sensitif (update)" on kv_store as restrictive for update
  using (public.is_owner() or not (key like 'modal-entry:%' or key like 'kas-koreksi:%' or key like 'closing:%' or key like 'trash:%'))
  with check (public.is_owner() or not (key like 'modal-entry:%' or key like 'kas-koreksi:%' or key like 'closing:%' or key like 'trash:%'));
create policy "Batasi tulis data sensitif (delete)" on kv_store as restrictive for delete
  using (public.is_owner() or not (key like 'modal-entry:%' or key like 'kas-koreksi:%' or key like 'closing:%' or key like 'trash:%'));

-- Cadangan otomatis (autobackup:) sengaja TIDAK dibatasi karena ditulis aplikasi saat dibuka siapa pun.
