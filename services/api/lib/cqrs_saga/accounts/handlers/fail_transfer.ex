defmodule CqrsSaga.Accounts.Handlers.FailTransfer do
  @behaviour Commanded.Commands.Handler

  alias CqrsSaga.Accounts.Aggregates.Transfer
  alias CqrsSaga.Accounts.Commands.FailTransfer
  alias CqrsSaga.Accounts.Events.TransferFailed

  @impl true
  def handle(%Transfer{transaction_id: nil}, %FailTransfer{}) do
    {:error, :transfer_not_found}
  end

  def handle(%Transfer{}, %FailTransfer{transfer_id: nil}) do
    {:error, :invalid_transfer_id}
  end

  def handle(%Transfer{status: status}, %FailTransfer{}) when status != "initiated" do
    {:error, :transfer_already_finalized}
  end

  def handle(%Transfer{}, %FailTransfer{} = command) do
    %TransferFailed{
      transfer_id: command.transfer_id,
      reason: command.reason
    }
  end
end
