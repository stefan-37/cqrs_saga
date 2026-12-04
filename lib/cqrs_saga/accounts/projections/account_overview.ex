defmodule CqrsSaga.Accounts.Projections.AccountOverview do
  use Ecto.Schema

  @primary_key {:id, :binary_id, autogenerate: false}
  @foreign_key_type :binary_id
  schema "account_overviews" do
    field :user_name, :string
    field :balance, :integer, default: 0
    field :status, :string
    field :transaction_count, :integer, default: 0

    belongs_to :user, CqrsSaga.Accounts.User

    timestamps(type: :utc_datetime)
  end
end
