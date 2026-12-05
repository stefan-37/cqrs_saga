defmodule CqrsSaga.Accounts.ProcessManagers.TransferMoneyIntegrationTest do
  use CqrsSaga.DataCase, async: false

  import Commanded.Assertions.EventAssertions
  import CqrsSaga.AccountsFixtures

  alias Commanded.Aggregates.Aggregate
  alias CqrsSaga.Accounts.Aggregates.{Account, Transfer}
  alias CqrsSaga.Accounts.Commands.{OpenAccount, TransferMoney}
  alias CqrsSaga.Accounts.Events.{MoneyDeposited, MoneyRefunded, MoneyWithdrawn, TransferFailed}
  alias CqrsSaga.App

  describe "transfer money saga" do
    test "transfers money between two opened accounts" do
      user = user_fixture()
      from_id = Ecto.UUID.generate()
      to_id = Ecto.UUID.generate()
      tx_id = Ecto.UUID.generate()

      assert :ok =
               App.dispatch(%OpenAccount{
                 account_id: from_id,
                 user_id: user.id,
                 initial_balance: 1000
               })

      assert :ok =
               App.dispatch(%OpenAccount{
                 account_id: to_id,
                 user_id: user.id,
                 initial_balance: 500
               })

      assert :ok =
               App.dispatch(%TransferMoney{
                 from_account_id: from_id,
                 to_account_id: to_id,
                 amount: 300,
                 transaction_id: tx_id
               })

      assert_receive_event(
        App,
        MoneyWithdrawn,
        &(&1.transaction_id == tx_id),
        fn event ->
          assert event.account_id == from_id
          assert event.amount == 300
        end
      )

      assert_receive_event(
        App,
        MoneyDeposited,
        &(&1.transaction_id == tx_id),
        fn event ->
          assert event.account_id == to_id
          assert event.amount == 300
        end
      )

      assert Aggregate.aggregate_state(App, Account, from_id).balance == 700
      assert Aggregate.aggregate_state(App, Account, to_id).balance == 800
    end

    test "refunds sender when receiver account does not exist" do
      user = user_fixture()
      from_id = Ecto.UUID.generate()
      missing_to_id = Ecto.UUID.generate()
      tx_id = Ecto.UUID.generate()

      assert :ok =
               App.dispatch(%OpenAccount{
                 account_id: from_id,
                 user_id: user.id,
                 initial_balance: 1000
               })

      assert :ok =
               App.dispatch(%TransferMoney{
                 from_account_id: from_id,
                 to_account_id: missing_to_id,
                 amount: 300,
                 transaction_id: tx_id
               })

      assert_receive_event(
        App,
        MoneyWithdrawn,
        &(&1.transaction_id == tx_id),
        fn event ->
          assert event.account_id == from_id
          assert event.amount == 300
        end
      )

      assert_receive_event(
        App,
        MoneyRefunded,
        &(&1.transaction_id == tx_id),
        fn event ->
          assert event.account_id == from_id
          assert event.amount == 300
        end
      )

      assert_receive_event(
        App,
        TransferFailed,
        &(&1.transfer_id == tx_id),
        fn event ->
          assert event.reason == "account_not_found"
        end
      )

      assert Aggregate.aggregate_state(App, Account, from_id).balance == 1000
      assert Aggregate.aggregate_state(App, Transfer, tx_id).status == "failed"
    end

    test "fails transfer when sender has insufficient balance" do
      user = user_fixture()
      from_id = Ecto.UUID.generate()
      to_id = Ecto.UUID.generate()
      tx_id = Ecto.UUID.generate()

      assert :ok =
               App.dispatch(%OpenAccount{
                 account_id: from_id,
                 user_id: user.id,
                 initial_balance: 100
               })

      assert :ok =
               App.dispatch(%OpenAccount{
                 account_id: to_id,
                 user_id: user.id,
                 initial_balance: 500
               })

      assert :ok =
               App.dispatch(%TransferMoney{
                 from_account_id: from_id,
                 to_account_id: to_id,
                 amount: 300,
                 transaction_id: tx_id
               })

      assert_receive_event(
        App,
        TransferFailed,
        &(&1.transfer_id == tx_id),
        fn event ->
          assert event.reason == "insufficient_balance"
        end
      )

      assert Aggregate.aggregate_state(App, Account, from_id).balance == 100
      assert Aggregate.aggregate_state(App, Account, to_id).balance == 500
      assert Aggregate.aggregate_state(App, Transfer, tx_id).status == "failed"
    end
  end
end
