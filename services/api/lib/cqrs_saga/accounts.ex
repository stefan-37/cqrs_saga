defmodule CqrsSaga.Accounts do
  @moduledoc """
  The Accounts context.
  """

  import Ecto.Query, warn: false
  alias CqrsSaga.Accounts.Projections.TransactionLedger
  alias CqrsSaga.Accounts.Projections.AccountOverview
  alias CqrsSaga.Accounts.Projections.TransferOverview
  alias CqrsSaga.Repo

  alias CqrsSaga.Accounts.User

  @doc """
  Returns the list of users.

  ## Examples

      iex> list_users()
      [%User{}, ...]

  """
  def list_users do
    Repo.all(User)
  end

  def list_account_overview do
    Repo.all(AccountOverview)
  end

  def list_account_overviews_by_user(user_id) do
    from(a in AccountOverview, where: a.user_id == ^user_id)
    |> Repo.all()
  end

  def list_transfer_overview do
    Repo.all(TransferOverview)
  end

  def data do
    Dataloader.Ecto.new(Repo, query: &query/2)
  end

  def query(queryable, _params) do
    queryable
  end

  @doc """
  Gets a single user.

  Raises if the User does not exist.

  ## Examples

      iex> get_user!(123)
      %User{}

  """
  def get_user!(id) do
    Repo.get!(User, id)
  end

  def get_user(id) do
    Repo.get(User, id)
  end

  def get_or_create_user(%{email: email, name: name}) do
    case Repo.get_by(User, email: email) do
      nil ->
        %User{}
        |> User.oauth_changeset(%{email: email, name: name})
        |> Repo.insert()

      user ->
        {:ok, user}
    end
  end

  def get_account_overview(id) do
    Repo.get(AccountOverview, id)
  end

  def get_transfer_overview(id) do
    Repo.get(TransferOverview, id)
  end

  def get_transaction_ledger(id) do
    from(a in TransactionLedger, where: a.account_id == ^id, order_by: [asc: a.inserted_at])
    |> Repo.all()
  end

  @doc """
  Creates a user.

  ## Examples

      iex> create_user(%{field: value})
      {:ok, %User{}}

      iex> create_user(%{field: bad_value})
      {:error, ...}

  """
  def create_user(attrs) do
    %User{}
    |> User.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a user.

  ## Examples

      iex> update_user(user, %{field: new_value})
      {:ok, %User{}}

      iex> update_user(user, %{field: bad_value})
      {:error, ...}

  """
  def update_user(%User{} = user, attrs) do
    user
    |> User.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a User.

  ## Examples

      iex> delete_user(user)
      {:ok, %User{}}

      iex> delete_user(user)
      {:error, ...}

  """
  def delete_user(%User{} = user) do
    Repo.delete(user)
  end

  @doc """
  Returns a data structure for tracking user changes.

  ## Examples

      iex> change_user(user)
      %Ecto.Changeset{...}

  """
  def change_user(%User{} = user, attrs \\ %{}) do
    User.changeset(user, attrs)
  end
end
