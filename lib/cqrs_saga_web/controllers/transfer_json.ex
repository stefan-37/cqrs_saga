defmodule CqrsSagaWeb.TransferJSON do
  alias CqrsSaga.Accounts.Projections.TransferOverview

  def index(%{transfers: transfers}) do
    %{data: for(transfer <- transfers, do: data(transfer))}
  end

  def show(%{transfer: transfer}) do
    %{data: data(transfer)}
  end

  defp data(%TransferOverview{} = transfer) do
    %{
      id: transfer.id,
      from_account_id: transfer.from_account_id,
      to_account_id: transfer.to_account_id,
      amount: transfer.amount,
      status: transfer.status,
      inserted_at: transfer.inserted_at,
      updated_at: transfer.updated_at
    }
  end
end
