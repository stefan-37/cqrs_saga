defmodule CqrsSaga.Repo.Migrations.CreateTabels do
  use Ecto.Migration

  def change do
    create table(:users, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :name, :string, null: false
      add :email, :string, null: false
      add :password_digest, :string, null: false

      timestamps(type: :utc_datetime)
    end

    create table(:accounts, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :user_id, references(:users, type: :binary_id, on_delete: :delete_all), null: false
      add :balance, :integer, default: 0, null: false
      add :status, :string, null: false

      timestamps(type: :utc_datetime)
    end

    create table(:transactions, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :sender_id, references(:accounts, type: :binary_id, on_delete: :delete_all), null: false

      add :receiver_id, references(:accounts, type: :binary_id, on_delete: :delete_all),
        null: false

      add :amount, :integer, null: false
      add :status, :string, null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:users, [:email])
    create index(:accounts, [:user_id])
    create index(:transactions, [:sender_id])
    create index(:transactions, [:receiver_id])
  end
end
