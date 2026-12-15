defmodule CqrsSagaWeb.Schema.AccountTypes do
  alias CqrsSaga.Accounts
  use Absinthe.Schema.Notation
  import Absinthe.Resolution.Helpers, only: [dataloader: 1]

  object :account do
    field :id, :id
    field :user_name, :string
    field :balance, :integer
    field :status, :string
    field :transaction_count, :integer
    field :sent_transfers, list_of(:transfer), resolve: dataloader(Accounts)
    field :received_transfers, list_of(:transfer), resolve: dataloader(Accounts)
  end

  object :transfer do
    field :id, :id
    field :amount, :integer
    field :status, :string
    field :from_account, :account, resolve: dataloader(Accounts)
    field :to_account, :account, resolve: dataloader(Accounts)
  end
end
