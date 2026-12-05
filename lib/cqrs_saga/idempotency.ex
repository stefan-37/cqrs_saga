defmodule CqrsSaga.Idempotency do
  @ttl_seconds 60

  def reserve(account_id, key, transaction_id) do
    redis_key = redis_key(account_id, key)

    case Redix.command(:redix, ["SET", redis_key, transaction_id, "NX", "EX", @ttl_seconds]) do
      {:ok, "OK"} -> :ok
      {:ok, nil} -> {:exists, Redix.command!(:redix, ["GET", redis_key])}
      {:error, _} = error -> error
    end
  end

  def release(account_id, key), do: Redix.command(:redix, ["DEL", redis_key(account_id, key)])

  defp redis_key(account_id, key), do: "transfer:#{account_id}:#{key}"
end
