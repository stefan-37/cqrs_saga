defmodule CqrsSagaWeb.Schema.AccountTypes do
  use Absinthe.Schema.Notation

  object :account do
    field :id, :id
    field :user_name, :string
    field :balance, :integer
    field :status, :string
    field :transaction_count, :integer
  end
end
