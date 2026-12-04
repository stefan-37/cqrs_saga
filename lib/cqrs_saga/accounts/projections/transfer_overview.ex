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

    timestamps(type: :utc_datetime)
  end
end
