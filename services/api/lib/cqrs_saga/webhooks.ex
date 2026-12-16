defmodule CqrsSaga.Webhooks do
  @stream "webhooks:events"

  def enqueue(url, transaction_id, status) do
    Redix.command(:redix, [
      "XADD",
      @stream,
      "*",
      "url",
      url,
      "transaction_id",
      transaction_id,
      "status",
      to_string(status),
      "status_url",
      "/api/transfers/#{transaction_id}"
    ])
  end
end
