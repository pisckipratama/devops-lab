CREATE ROLE "{{name}}" WITH LOGIN PASSWORD '{{password}}' VALID UNTIL '{{expiration}}' IN ROLE miniflux_owner;
ALTER ROLE "{{name}}" SET role = 'miniflux_owner';
