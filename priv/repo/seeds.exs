# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     CqrsSaga.Repo.insert!(%CqrsSaga.SomeSchema{})
#
# We recommend using the bang functions (`insert!`, `update!`
# and so on) as they will fail if something goes wrong.

alias CqrsSaga.Accounts.User

CqrsSaga.Accounts.create_user(%User{
  name: "Stefan",
  email: "test@gmail.com",
  password_digest: "12345"
})
