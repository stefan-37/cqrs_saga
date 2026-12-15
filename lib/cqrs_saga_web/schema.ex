defmodule CqrsSagaWeb.Schema do
  use Absinthe.Schema
  import_types(CqrsSagaWeb.Schema.AccountTypes)

  alias CqrsSagaWeb.Resolvers

  query do
    @desc "get all accounts"
    field :accounts, list_of(:account) do
      resolve(&Resolvers.Accounts.list_accounts/3)
    end

    @desc "get account by id"
    field :account, :account do
      arg(:id, non_null(:id))
      resolve(&Resolvers.Accounts.get_account/3)
    end
  end
end
