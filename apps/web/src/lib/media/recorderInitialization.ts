type InitialRead<T> = {
  load: () => Promise<T>;
  onSuccess: (value: T) => void;
  onError: (error: unknown) => void;
};

async function runRead<T>({ load, onSuccess, onError }: InitialRead<T>) {
  await Promise.resolve().then(load).then(onSuccess, onError);
}

export async function initializeRecorder<Remote, Local, Pending>(
  remote: InitialRead<Remote>,
  local: InitialRead<Local>,
  pending: InitialRead<Pending>,
) {
  await Promise.all([runRead(remote), runRead(local), runRead(pending)]);
}
