defmodule Rivet.Ident.User.ExtId.Lib do
  use Rivet.Ident
  use Rivet.Ecto.Collection.Context, model: User.ExtId

  def get(origin, key) do
    #   with {:ok, ext_id} <- User.ExtId.one(origin: origin, ext_id: key) do
    #     from(i in User.ExtId, where: i.origin == ^origin and i.ext_id == ^key)
    #     |> @repo.update_all(set: [updated_at: DateTime.utc_now()])
    #
    #     {:ok, ext_id}
    #   end

    with {:ok, ext_id} <- User.ExtId.one(origin: origin, ext_id: key),
         {:ok, _} <- touch(origin, key),
         do: {:ok, ext_id}
  end

  defp touch(origin, key) do
    from(i in User.ExtId, where: i.origin == ^origin and i.ext_id == ^key)
    |> User.ExtId.update_many(set: [updated_at: DateTime.utc_now()])
  end

  def put(%User{id: id}, origin, key) when is_binary(origin) and is_binary(key) do
    case User.ExtId.one(origin: origin, ext_id: key) do
      {:ok, %{user_id: ^id}} = pass -> pass
      {:ok, _} -> {:error, "ExtId exists"}
      {:error, :not_found} -> User.ExtId.create(%{user_id: id, origin: origin, ext_id: key})
    end
  end
end
