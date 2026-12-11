/** First characters of a long id (e.g. a UUID), for narrow table cells. */
export const shortId = (id: string) =>
  id.length > 14 ? `${id.slice(0, 12)}…` : id;
