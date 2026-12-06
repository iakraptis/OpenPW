#region Copyright & License Information
/*
 * Copyright (c) The OpenPW Developers and Contributors
 * This file is part of OpenPW, which is free software. It is made
 * available to you under the terms of the GNU General Public License
 * as published by the Free Software Foundation, either version 3 of
 * the License, or (at your option) any later version. For more
 * information, see COPYING.
 */
#endregion

namespace OpenRA.Mods.Pw
{
	// OpenPW's own display settings (settings.yaml, the PwDisplay node), set on the settings' Display page
	// (PwDisplaySettingsLogic). Each player's own: they change how the game looks, not how it plays.
	[YamlNode("PwDisplay", shared: false)]
	public class PwDisplaySettings : SettingsModule
	{
		[Desc("Newer effect art in place of the original's (and OpenPW's own stand-ins for it): the Wizard's lightning whip",
			"(PVFX Foundry) instead of the drawn stand-in for the original's beam. On by default.")]
		public bool ModernizedEffects = true;

		public static PwDisplaySettings Current => Game.ModData.GetSettings<PwDisplaySettings>();
	}
}
