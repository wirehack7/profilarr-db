-- @operation: export
-- @entity: batch
-- @name: harden 3d detection
-- @exportedAt: 2026-12-19T00:00:00.000Z

-- Unwanted: 3D (score -100000 in every profile, set in op 16) missed several
-- common 3D tags. The pattern now also catches:
--   BluRay3D / Bluray.3D / BD3D   (3D Blu-ray sources)
--   MVC                          (Blu-ray 3D codec, upper case only)
--   FSBS, H-SBS, H-OU, FOU, HTAB, Full-OU, Half-TAB ...
-- Single-letter prefixes (H/F + SBS/OU/TAB) and MVC only match in upper case,
-- so titles such as "Pierrot le Fou" are not hit. AC3D / DTSD (external
-- audio tags) are still not matched thanks to the word boundary.

update "regular_expressions" set "pattern" = '(?i)\b(3D|BD3D|Blu[-_. ]?Ray[-_. ]?3D|H?SBS|HOU|(Half|Full)[-_. ]?(SBS|OU|TAB)|(?-i:MVC|[HF][-_. ]?(SBS|OU|TAB)))\b' where "name" = 'Unwanted: 3D :: 3D';
update "custom_formats" set "description" = 'Rejects 3D releases (3D, BluRay3D, MVC, SBS/OU/TAB in half and full)' where "name" = 'Unwanted: 3D';
