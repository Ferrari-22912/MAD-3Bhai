import { createClient } from 'npm:@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers':
    'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

function response(body: Record<string, unknown>, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  });
}

async function listUserFiles(
  adminClient: ReturnType<typeof createClient>,
  folder: string,
): Promise<string[]> {
  const files: string[] = [];
  let offset = 0;

  while (true) {
    const { data, error } = await adminClient.storage
      .from('recipe-images')
      .list(folder, {
        limit: 100,
        offset,
        sortBy: { column: 'name', order: 'asc' },
      });
    if (error) throw error;

    for (const entry of data) {
      const path = `${folder}/${entry.name}`;
      if (entry.id === null) {
        files.push(...(await listUserFiles(adminClient, path)));
      } else {
        files.push(path);
      }
    }

    if (data.length < 100) break;
    offset += data.length;
  }

  return files;
}

async function removeUserFiles(
  adminClient: ReturnType<typeof createClient>,
  userId: string,
): Promise<void> {
  const { data: bucket, error: bucketError } =
    await adminClient.storage.getBucket('recipe-images');
  if (bucketError) {
    // Storage is optional; skip only if this project has not created its bucket.
    if (bucketError.statusCode === '404') return;
    throw bucketError;
  }
  if (!bucket) return;

  const paths = await listUserFiles(adminClient, userId);
  for (let index = 0; index < paths.length; index += 100) {
    const { error } = await adminClient.storage
      .from('recipe-images')
      .remove(paths.slice(index, index + 100));
    if (error) throw error;
  }
}

Deno.serve(async (request: Request) => {
  if (request.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  if (request.method !== 'POST') {
    return response({ error: 'Method not allowed.' }, 405);
  }

  const authorization = request.headers.get('Authorization');
  const accessToken = authorization?.replace(/^Bearer\s+/i, '').trim();
  const supabaseUrl = Deno.env.get('SUPABASE_URL');
  const anonKey = Deno.env.get('SUPABASE_ANON_KEY');
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');

  if (!accessToken) return response({ error: 'Authentication required.' }, 401);
  if (!supabaseUrl || !anonKey || !serviceRoleKey) {
    console.error('Account deletion is missing server configuration.');
    return response({ error: 'Account deletion is not configured.' }, 503);
  }

  const userClient = createClient(supabaseUrl, anonKey, {
    auth: { autoRefreshToken: false, persistSession: false },
  });
  const { data, error: userError } = await userClient.auth.getUser(accessToken);
  if (userError || !data.user) {
    return response({ error: 'Your session is invalid or expired.' }, 401);
  }

  const adminClient = createClient(supabaseUrl, serviceRoleKey, {
    auth: { autoRefreshToken: false, persistSession: false },
  });

  try {
    await removeUserFiles(adminClient, data.user.id);
  } catch (error) {
    console.error('Could not remove authenticated account storage:', error);
    return response({ error: 'Could not remove account data.' }, 500);
  }

  const { error: deletionError } = await adminClient.auth.admin.deleteUser(
    data.user.id,
  );
  if (deletionError) {
    console.error(
      'Could not delete authenticated account:',
      deletionError.message,
    );
    return response({ error: 'Could not delete the account.' }, 500);
  }

  return response({ deleted: true });
});
