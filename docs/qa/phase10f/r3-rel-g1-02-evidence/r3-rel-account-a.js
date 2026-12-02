async page => {
 await page.getByRole('button',{name:'退出登录',exact:true}).waitFor();
 const first=await (await page.request.get(new URL('/api/v1/auth/session',page.url()).href)).json();
 if(!first.id)throw Error('No real session');
 await page.screenshot({path:'output/playwright/receiver-g1-02-account-a.png'});
 await page.getByRole('button',{name:'退出登录',exact:true}).click();
 await page.waitForURL('**/login');
 const expired=await page.request.get(new URL('/api/v1/auth/session',page.url()).href);
 if(expired.status()!==401)throw Error('Logout did not revoke session');
 return {passed:true,accountA:first.id,loggedOut:true};
}
