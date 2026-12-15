defmodule CqrsSagaWeb.Schema do
  use Absinthe.Schema
  import_types(CqrsSagaWeb.Schema.AccountTypes)

  alias CqrsSaga.Accounts
  alias CqrsSagaWeb.Resolvers

  def context(ctx) do
    loader =
      Dataloader.new()
      |> Dataloader.add_source(Accounts, Accounts.data())

    Map.put(ctx, :loader, loader)
  end

  def plugins do
    [Absinthe.Middleware.Dataloader] ++ Absinthe.Plugin.defaults()
  end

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
