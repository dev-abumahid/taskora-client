import {
  SettingsAlert,
  SettingsCard,
} from "@/components/provider-settings/settings-card";
import { QueryState } from "@/components/shared/query-state";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { getApiErrorMessage } from "@/lib/api-error";
import {
  useAddCardSessionMutation,
  useDeleteCardMutation,
  useGetSavedCardsQuery,
  useSetDefaultCardMutation,
} from "@/redux/apis/seeker.api";
import { PATHS } from "@/routes/paths";
import type { T_saved_card } from "@/types/seeker";
import { LoaderCircle, Plus, RotateCw } from "lucide-react";
import { useState } from "react";
import { SavedCardItem } from "./saved-card-item";

type Notice = { type: "error" | "success"; message: string };

const errorText = (error: unknown, fallback: string) =>
  getApiErrorMessage(
    error as Parameters<typeof getApiErrorMessage>[0],
    fallback,
  );

/** Saved cards: set the default, remove one, or add one through Stripe. */
export function CardsTab() {
  const { data: cards = [], isLoading, isFetching, isError, refetch } =
    useGetSavedCardsQuery();
  const [addCard, { isLoading: isAdding }] = useAddCardSessionMutation();
  const [setDefault] = useSetDefaultCardMutation();
  const [deleteCard] = useDeleteCardMutation();
  const [busy, setBusy] = useState<{
    cardId: string;
    action: "default" | "delete";
  } | null>(null);
  const [notice, setNotice] = useState<Notice | null>(null);

  const run = async (
    card: T_saved_card,
    action: "default" | "delete",
  ) => {
    setNotice(null);
    setBusy({ cardId: card.cardId, action });
    try {
      if (action === "default") {
        await setDefault(card.cardId).unwrap();
        setNotice({
          type: "success",
          message: `Card ${card.last4} is now set as default`,
        });
      } else {
        await deleteCard(card.cardId).unwrap();
        setNotice({ type: "success", message: "Card removed successfully" });
      }
    } catch (error) {
      setNotice({
        type: "error",
        message: errorText(
          error,
          action === "default"
            ? "Failed to set default card"
            : "Failed to remove card",
        ),
      });
    } finally {
      setBusy(null);
    }
  };

  const startAddCard = async () => {
    setNotice(null);
    try {
      const url = await addCard().unwrap();
      if (!url) {
        setNotice({ type: "error", message: "Failed to add card" });
        return;
      }
      // Where to come back to after Stripe, as the Flutter app stored it.
      sessionStorage.setItem("return_to", PATHS.seekerSettingsCards);
      window.location.href = url;
    } catch (error) {
      setNotice({ type: "error", message: errorText(error, "Failed to add card") });
    }
  };

  return (
    <SettingsCard
      title="Saved Cards"
      description="Cards you can pay with. Pick one to make it your default."
      action={
        <Button
          type="button"
          variant="ghost"
          size="icon"
          aria-label="Refresh cards"
          title="Refresh cards"
          disabled={isFetching}
          onClick={() => void refetch()}
        >
          <RotateCw className={isFetching ? "animate-spin" : undefined} />
        </Button>
      }
    >
      <div className="flex flex-col gap-4">
        <QueryState
          isLoading={isLoading}
          isError={isError}
          isEmpty={cards.length === 0}
          onRetry={refetch}
          loading={
            <div className="flex flex-col gap-3" aria-busy="true">
              <Skeleton className="h-16 rounded-lg" />
              <Skeleton className="h-16 rounded-lg" />
            </div>
          }
          errorMessage="Failed to load cards."
          emptyMessage="No saved cards found."
        >
          <ul className="flex flex-col gap-3">
            {cards.map((card) => (
              <SavedCardItem
                key={card.cardId}
                card={card}
                isDeleting={
                  busy?.cardId === card.cardId && busy.action === "delete"
                }
                isSettingDefault={
                  busy?.cardId === card.cardId && busy.action === "default"
                }
                onSetDefault={() => void run(card, "default")}
                onDelete={() => void run(card, "delete")}
              />
            ))}
          </ul>
        </QueryState>

        {notice && <SettingsAlert type={notice.type} message={notice.message} />}

        <Button
          type="button"
          variant="outline"
          className="h-10 w-full sm:w-52"
          disabled={isAdding}
          onClick={() => void startAddCard()}
        >
          {isAdding ? (
            <LoaderCircle className="animate-spin" data-icon="inline-start" />
          ) : (
            <Plus data-icon="inline-start" />
          )}
          {isAdding ? "Opening Stripe..." : "Add New Card"}
        </Button>
      </div>
    </SettingsCard>
  );
}
