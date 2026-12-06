defmodule CqrsSaga.Accounts.Projections.TransactionLedger do
  use Ecto.Schema

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "transaction_ledgers" do
    field :account_id, :binary_id
    field :amount, :integer
    field :transaction_type, :string

    timestamps(type: :utc_datetime)
  end
end
