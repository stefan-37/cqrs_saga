defmodule CqrsSaga.Accounts.ProcessManagers.TransferMoney do
  use Commanded.ProcessManagers.ProcessManager,
    application: CqrsSaga.App,
    name: "Accounts.ProcessManagers.TransferMoney"

  alias Commanded.ProcessManagers.FailureContext
  alias CqrsSaga.Accounts.Commands.{DepositMoney, RefundMoney, WithdrawMoney}
  alias CqrsSaga.Accounts.Events.{MoneyDeposited, MoneyRefunded, MoneyTransferred, MoneyWithdrawn}

  @derive Jason.Encoder
  defstruct [:transaction_id, :from_account_id, :to_account_id, :amount, :status]

  @impl true
  def interested?(%MoneyTransferred{transaction_id: id}) when not is_nil(id), do: {:start, id}
  def interested?(%MoneyWithdrawn{transaction_id: id}) when not is_nil(id), do: {:continue, id}
  def interested?(%MoneyDeposited{transaction_id: id}) when not is_nil(id), do: {:stop, id}
  def interested?(%MoneyRefunded{transaction_id: id}) when not is_nil(id), do: {:stop, id}
  def interested?(_event), do: false

  @impl true
  def handle(%__MODULE__{}, %MoneyTransferred{} = event) do
    %WithdrawMoney{
      account_id: event.from_account_id,
      amount: event.amount,
      transaction_id: event.transaction_id
    }
  end

  def handle(%__MODULE__{} = pm, %MoneyWithdrawn{}) do
    %DepositMoney{
      account_id: pm.to_account_id,
      balance: pm.amount,
      transaction_id: pm.transaction_id
    }
  end

  @impl true
  def apply(%__MODULE__{} = pm, %MoneyTransferred{} = event) do
    %__MODULE__{
      pm
      | transaction_id: event.transaction_id,
        from_account_id: event.from_account_id,
        to_account_id: event.to_account_id,
        amount: event.amount,
        status: :transfer_requested
    }
  end

  def apply(%__MODULE__{} = pm, %MoneyWithdrawn{}) do
    %__MODULE__{pm | status: :withdrawn}
  end

  @impl true
  def error({:error, _reason}, %WithdrawMoney{}, _failure_context) do
    :skip
  end

  def error(
        {:error, _reason},
        %DepositMoney{},
        %FailureContext{process_manager_state: pm} = failure_context
      ) do
    refund = %RefundMoney{
      account_id: pm.from_account_id,
      amount: pm.amount,
      transaction_id: pm.transaction_id
    }

    {:continue, [refund], failure_context}
  end
end
