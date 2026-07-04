# openproject

## Alterar senha do admin

```sh
docker exec -it openproject bash
```

```ruby
user = User.find_by!(id:1)
user.activate
user.failed_login_count = 0
user.login = "admin"
user.firstname = "admin"
user.password = user.password_confirmation = "dummy-password"
user.save!
```

## Referências

<https://github.com/opf/openproject>
<https://guides.rubyonrails.org/configuring.html#configuring-a-database>
<https://www.openproject.org/docs/installation-and-operations/configuration/environment>
<https://www.openproject.org/docs/installation-and-operations/installation/docker>
<https://www.openproject.org/pt/edicao-community>
