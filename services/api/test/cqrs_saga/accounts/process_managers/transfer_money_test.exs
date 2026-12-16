defmodule CqrsSaga.Accounts.ProcessManagers.TransferMoneyTest do
  use ExUnit.Case, async: true

  alias Commanded.ProcessManagers.FailureContext
  alias CqrsSaga.Accounts.Commands.{DepositMoney, FailTransfer, RefundMoney, WithdrawMoney}

  alias CqrsSaga.Accounts.Events.{
    MoneyDeposited,
    MoneyTransferred,
    MoneyWithdrawn,
    TransferFailed
  }

  alias CqrsSaga.Accounts.ProcessManagers.TransferMoney

  describe "interested?/1" do
    test "starts on MoneyTransferred with transaction_id" do
      id = Ecto.UUID.generate()
      assert {:start, ^id} = TransferMoney.interested?(%MoneyTransferred{transaction_id: id})
    end

    test "continues on MoneyWithdrawn with transaction_id" do
      id = Ecto.UUID.generate()
      assert {:continue, ^id} = TransferMoney.interested?(%MoneyWithdrawn{transaction_id: id})
    end

    test "stops on MoneyDeposited and TransferFailed" do
      id = Ecto.UUID.generate()
      assert {:stop, ^id} = TransferMoney.interested?(%MoneyDeposited{transaction_id: id})
      assert {:stop, ^id} = TransferMoney.interested?(%TransferFailed{transfer_id: id})
    end

    test "ignores manual withdrawals and deposits without transaction_id" do
      refute TransferMoney.interested?(%MoneyWithdrawn{transaction_id: nil})
      refute TransferMoney.interested?(%MoneyDeposited{transaction_id: nil})
    end
  end

  describe "happy path" do
    test "dispatches WithdrawMoney then DepositMoney" do
      tx_id = Ecto.UUID.generate()
      from_id = Ecto.UUID.generate()
      to_id = Ecto.UUID.generate()

      started = %MoneyTransferred{
        transaction_id: tx_id,
        from_account_id: from_id,
        to_account_id: to_id,
        amount: 300
      }

      pm = TransferMoney.apply(%TransferMoney{}, started)

      assert %WithdrawMoney{account_id: ^from_id, amount: 300, transaction_id: ^tx_id} =
               TransferMoney.handle(%TransferMoney{}, started)

      withdrawn = %MoneyWithdrawn{account_id: from_id, amount: 300, transaction_id: tx_id}
      pm = TransferMoney.apply(pm, withdrawn)

      assert %DepositMoney{account_id: ^to_id, amount: 300, transaction_id: ^tx_id} =
               TransferMoney.handle(pm, withdrawn)
    end
  end

  describe "error/3 compensation" do
    test "dispatches FailTransfer when WithdrawMoney fails" do
      tx_id = Ecto.UUID.generate()
      from_id = Ecto.UUID.generate()

      pm = %TransferMoney{
        transaction_id: tx_id,
        from_account_id: from_id,
        to_account_id: Ecto.UUID.generate(),
        amount: 300,
        status: :transfer_requested
      }

      failed_cmd = %WithdrawMoney{account_id: from_id, amount: 300, transaction_id: tx_id}
      ctx = %FailureContext{process_manager_state: pm}

      assert {:continue, [%FailTransfer{transfer_id: ^tx_id, reason: "insufficient_balance"}],
              ^ctx} =
               TransferMoney.error({:error, :insufficient_balance}, failed_cmd, ctx)
    end

    test "dispatches RefundMoney and FailTransfer when DepositMoney fails" do
      tx_id = Ecto.UUID.generate()
      from_id = Ecto.UUID.generate()
      to_id = Ecto.UUID.generate()

      pm = %TransferMoney{
        transaction_id: tx_id,
        from_account_id: from_id,
        to_account_id: to_id,
        amount: 300,
        status: :withdrawn
      }

      failed_cmd = %DepositMoney{account_id: to_id, amount: 300, transaction_id: tx_id}
      ctx = %FailureContext{process_manager_state: pm}

      assert {:continue,
              [
                %RefundMoney{account_id: ^from_id, amount: 300, transaction_id: ^tx_id},
                %FailTransfer{transfer_id: ^tx_id, reason: "account_not_found"}
              ], ^ctx} =
               TransferMoney.error({:error, :account_not_found}, failed_cmd, ctx)
    end
  end
end
