defmodule CqrsSaga.Repo.Migrations.MakeUserPasswordDigestNullable do
  use Ecto.Migration

  def change do
    alter table(:users) do
      modify :password_digest, :string, null: true, from: {:string, null: false}
    end
  end
end
