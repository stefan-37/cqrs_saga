defmodule CqrsSaga.Repo.Migrations.CreateAccountOverviews do
  use Ecto.Migration

  def change do
    create table(:account_overviews, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :user_id, references(:users, type: :binary_id, on_delete: :delete_all), null: false
      add :user_name, :string, null: false
      add :balance, :integer, default: 0, null: false
      add :status, :string, null: false
      add :transaction_count, :integer, default: 0, null: false

      timestamps(type: :utc_datetime)
    end

    create index(:account_overviews, [:user_id])
  end
end
