defmodule CqrsSaga.Accounts.Handlers.OpenAccountTest do
  use CqrsSaga.AggregateCase, async: true

  alias CqrsSaga.Accounts.Aggregates.Account
  alias CqrsSaga.Accounts.Commands.OpenAccount
  alias CqrsSaga.Accounts.Events.AccountOpened
  alias CqrsSaga.Accounts.Handlers.OpenAccount, as: Handler

  describe "open account" do
    test "succeeds with a valid balance" do
      command = %OpenAccount{
        account_id: Ecto.UUID.generate(),
        user_id: Ecto.UUID.generate(),
        initial_balance: 1000
      }

      event = Handler.handle(%Account{}, command)
      account = Account.apply(%Account{}, event)

      assert account == %Account{
               account_id: command.account_id,
               user_id: command.user_id,
               balance: command.initial_balance,
               status: "opened"
             }
    end

    test "succeeds with 0 initial balance" do
      command = %OpenAccount{
        account_id: Ecto.UUID.generate(),
        user_id: Ecto.UUID.generate(),
        initial_balance: 0
      }

      assert %AccountOpened{initial_balance: 0} = Handler.handle(%Account{}, command)
    end

    for bad_balance <- [-1000, "1000"] do
      test "fails when initial balance is #{inspect(bad_balance)}" do
        command = %OpenAccount{
          account_id: Ecto.UUID.generate(),
          user_id: Ecto.UUID.generate(),
          initial_balance: unquote(bad_balance)
        }

        assert {:error, :invalid_initial_balance} = Handler.handle(%Account{}, command)
      end
    end

    test "fails when account is already opened" do
      %{account: account} = opened_account()

      command = %OpenAccount{
        account_id: account.account_id,
        user_id: account.user_id,
        initial_balance: 1000
      }

      assert {:error, :account_already_opened} = Handler.handle(account, command)
    end
  end
end
