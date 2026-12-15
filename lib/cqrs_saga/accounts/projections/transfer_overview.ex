defmodule CqrsSaga.Accounts.Projections.TransferOverview do
  use Ecto.Schema

  @primary_key {:id, :binary_id, autogenerate: false}
  @foreign_key_type :binary_id
  schema "transfer_overviews" do
    field :amount, :integer
    field :status, :string
    field :from_account_id, :binary_id
    field :to_account_id, :binary_id
    field :webhook_url, :string

    belongs_to :to_account, CqrsSaga.Accounts.Projections.AccountOverview,
      foreign_key: :to_account_id,
      define_field: false

    belongs_to :from_account, CqrsSaga.Accounts.Projections.AccountOverview,
      foreign_key: :from_account_id,
      define_field: false

    timestamps(type: :utc_datetime)
  end
end
