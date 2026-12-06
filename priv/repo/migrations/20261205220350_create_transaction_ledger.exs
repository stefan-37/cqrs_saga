defmodule CqrsSaga.Repo.Migrations.CreateTransactionLedger do
  use Ecto.Migration

  def change do
    create table(:transaction_ledgers, primary_key: false) do
      add :id, :binary_id, primary_key: true

      add :account_id, :binary_id, null: false
      add :amount, :integer, null: false
      add :transaction_type, :string, null: false

      timestamps(type: :utc_datetime)
    end

    create index(:transaction_ledgers, [:account_id])
  end
end
