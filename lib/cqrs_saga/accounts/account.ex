defmodule CqrsSaga.Accounts.Account do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "accounts" do
    field :balance, :integer, default: 0
    field :status, :string

    timestamps(type: :utc_datetime)
    belongs_to :user, CqrsSaga.Accounts.User, type: :binary_id
    has_many :transactions, CqrsSaga.Accounts.Transaction, foreign_key: :sender_id
  end

  @doc false
  def changeset(account, attrs) do
    account
    |> cast(attrs, [:balance, :status, :user_id])
    |> validate_required([:balance, :status, :user_id])
  end
end
