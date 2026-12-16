defmodule CqrsSaga.Repo.Migrations.CreateTransferOverview do
  use Ecto.Migration

  def change do
    create table(:transfer_overviews, primary_key: false) do
      add :id, :binary_id, primary_key: true

      add :from_account_id, :binary_id, null: false
      add :to_account_id, :binary_id, null: false
      add :amount, :integer, null: false
      add :status, :string, null: false
      add :webhook_url, :string

      timestamps(type: :utc_datetime)
    end

    create index(:transfer_overviews, [:from_account_id])
    create index(:transfer_overviews, [:to_account_id])
  end
end
