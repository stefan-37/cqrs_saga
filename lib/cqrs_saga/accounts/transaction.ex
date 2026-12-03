defmodule CqrsSaga.Accounts.Transaction do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "transactions" do
    field :amount, :integer
    field :status, :string

    timestamps(type: :utc_datetime)
    belongs_to :sender, CqrsSaga.Accounts.Account
    belongs_to :receiver, CqrsSaga.Accounts.Account
  end

  @doc false
  def changeset(transaction, attrs) do
    transaction
    |> cast(attrs, [:sender_id, :receiver_id, :amount, :status])
    |> validate_required([:sender_id, :receiver_id, :amount, :status])
  end
end
