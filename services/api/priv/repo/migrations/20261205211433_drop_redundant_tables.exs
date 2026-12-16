defmodule CqrsSaga.Repo.Migrations.DropRedundantTabels do
  use Ecto.Migration

  def change do
    drop table(:transactions)
    drop table(:accounts)
  end
end
